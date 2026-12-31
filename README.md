# Realtime Systems Lab

Java 21 · Netty 4.1.142.Final · Go 1.23 이상

## 실험 02-A — 큐가 이미 꽉 찼을 때의 SYN

**가설** · 신규 SYN에 응답이 없으면 클라이언트는 연결을 완료하지 못하고 재전송을 기다린다.

Boss를 10초 중단하고 11개 연결로 대기열을 채운 다음, 포트 20002에서 별도 연결을 시도했다. WSL2 Linux 5.15.167.4에서 SO_BACKLOG=10일 때 실제 LISTEN Recv-Q는 11이었다. 이 커널의 [포화 검사](https://github.com/torvalds/linux/blob/v5.15/include/net/sock.h#L900)는 현재 길이가 한도를 초과했는지 비교한다. 다른 환경에서도 같은 개수라고 가정하지 말고 ss로 확인한다.

| 최초 SYN 이후 | [패킷과 소켓 기록](results/02-A.txt) |
|---|---|
| 0 / 1.024 / 3.104 / 7.184초 | 같은 SYN을 보냈지만 SYN+ACK가 없었다. ListenOverflows와 ListenDrops는 실험 전체에서 각각 4 증가했다. |
| 약 11초 | 대기열은 0으로 비었지만 클라이언트는 여전히 SYN-SENT였다. |
| 15.504초 | 다섯 번째 SYN에 첫 SYN+ACK가 왔다. 연결이 완료되고 1바이트 에코를 확인했다. |

**결론** · Boss 복구와 클라이언트가 복구를 확인하는 시점 사이에 약 5.5초 차이가 있었다. 이 연결은 다음 SYN을 보내야 진행됐다. [Linux의 신규 SYN 처리 경로](https://github.com/torvalds/linux/blob/v5.15/net/ipv4/tcp_input.c#L6397)와 일치한다. 단일 실행이므로 재전송 시각은 예시다.

### 02-A 재현

Linux에서 iproute2, tcpdump, unshare와 네트워크 네임스페이스 생성 권한이 필요하다. JDK 21과 Go로 빌드한 뒤 실험만 관리자 권한으로 실행한다. 스크립트는 새 네임스페이스에서 루프백만 활성화한다. Go의 t는 Boss 중단 확인부터, tcpdump는 최초 SYN부터 측정한다.

```bash
./gradlew :server:test :server:installDist
mkdir -p bin
(cd loadgen && go build -o ../bin/queue ./cmd/queue)
sudo bash queue.sh
```

## 실험 01 — Boss가 10초간 멈춰도 TCP 연결은 성공할까?

WSL2 Linux 5.15의 루프백에서 Boss와 Worker를 각 1개씩 분리했다. 기존 연결로 제어 바이트를 보내면 Boss가 작업 시작 신호를 기존 Worker에 전달하고 0초 또는 10초 동안 대기한다. Go 클라이언트는 신호를 받은 직후 새 연결을 열고 1바이트를 보낸다. 모든 신규 연결 시간은 Dial 시작부터 측정했다.

| Boss 대기 | 연결 완료 | 쓰기 반환 | 첫 에코 수신 |
|---|---:|---:|---:|
| 0초 | 0.127 ms | 0.185 ms | 11.788 ms |
| 10초 | 0.108 ms | 0.118 ms | 10,002.744 ms |

[실측 로그](results/01-boss-pause.txt)에서 클라이언트 포트 60836을 따라가면 다음 순서를 확인할 수 있다.

1. Boss가 대기하는 동안 커널이 TCP 연결을 수립했다. LISTEN의 Recv-Q가 1이므로 수락 대기 연결이 하나 있었다.
2. 같은 시점에 신규 연결의 ESTAB Recv-Q는 1바이트였다. 데이터는 해당 연결의 커널 수신 버퍼에서 기다렸다. 쓰기 반환만으로는 상대 애플리케이션이 읽었다고 판단할 수 없다.
3. 기존 연결(60830)은 초당 한 번씩 10회 모두 응답했다. RTT는 0.414~0.655 ms였다.
4. Boss 작업이 끝난 뒤 신규 채널이 Worker에서 활성화됐다. 에코를 수신했고 LISTEN Recv-Q는 0으로 돌아왔다.

신규 연결은 조건별 1개다. 시작 직후의 JVM 워밍업과 스케줄링 영향이 있으므로 수치를 일반적인 처리 성능으로 해석하지 않는다. 수락 대기열 포화와 물리 NIC는 실험 범위 밖이다.

## 재현

Linux에서 JDK 21, Go, ss가 필요하다. 루트에서 아래 명령을 실행한다. 127.0.0.1:9000은 비워 둔다.

```bash
./gradlew :server:installDist
mkdir -p bin
(cd loadgen && go build -o ../bin/probe .)
bash experiment.sh
```

Windows PowerShell에서는 다음 명령을 사용한다. 두 터미널에서 server를 먼저 실행하고 READY 출력 후 loadgen을 실행한다. 이 방식은 Linux의 ss 측정을 생략한다. 서버는 Ctrl+C로 종료한다.

```powershell
.\dev.ps1 check
.\dev.ps1 server
.\dev.ps1 loadgen
```

서버는 로컬 실험 전용이다. 1바이트 단위로 처리하며 값 0과 10은 제어용으로 예약한다. 일반 텍스트의 줄바꿈도 값 10에 해당하므로 전용 클라이언트를 사용한다.
