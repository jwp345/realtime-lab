# 01~03-E 측정값 재검토

기존 로그는 그대로 두었다. 01, 02-A/B, 03-C/D/E는 저장된 로그와 실행 코드를 다시 확인했다. 03-A/B는 같은 프로그램을 다시 실행해 TCP 내부 통계를 추가했다. [03-F](03-F.md)에서는 별도 할당기로 Netty 쪽을 교차 검증했다.

## 01 · 같은 Recv-Q 열에서 1의 의미가 다르다

[원본](../results/01-boss-pause.txt)에서 LISTEN의 1은 수락을 기다리는 연결 한 개, ESTAB의 1은 애플리케이션이 읽지 않은 데이터 한 바이트다. 대기열에는 연결이 있고 데이터는 그 연결의 소켓에 있다. LISTEN의 Send-Q 4096은 backlog 한도다. [Linux tcp_diag_get_info](https://github.com/torvalds/linux/blob/v5.15/net/ipv4/tcp_diag.c#L18-L31)는 상태에 따라 같은 열을 다른 식으로 채운다.

같은 로그에서 connect=107.706 µs와 write_done_at=118.186 µs는 모두 Dial 시작 기준이다. 둘의 차이 10.480 µs는 연결 반환 후 쓰기 반환까지 측정한 경과 시간이며 순수 시스템 콜 시간은 분리하지 않았다. 10.002744초도 같은 시작점의 첫 에코 시각이다.

## 02-A · 아직 연결되지 않았는데 Send-Q가 왜 1인가?

[원본](../results/02-A.txt)에서 SYN-SENT 시점에는 Go의 Dial이 반환되기 전이라 페이로드를 쓰지 않았다. Linux TCP의 해당 열은 write_seq − snd_una로 계산한다. [SYN 생성 코드](https://github.com/torvalds/linux/blob/v5.15/net/ipv4/tcp_output.c#L3576)에서 SYN은 시퀀스 번호 하나를 소비한다. ACK가 없을 때의 1은 이 차이다. 02-B의 ESTAB Send-Q 1과 구별해야 한다.

backlog=10에서 11개가 대기한 이유는 이 버전의 [포화 조건](https://github.com/torvalds/linux/blob/v5.15/include/net/sock.h#L900)이 길이 > 한도이기 때문이다. 길이 10에서 한 개 더 등록되고 11일 때 포화로 판단했다. 재시도 시각은 최초 SYN 기준 1.024, 3.104, 7.184, 15.504초다. 간격은 각각 약 1.024, 2.080, 4.080, 8.320초다. 약 5.5초의 추가 대기는 이 실행에서 관측한 위상 차이다.

## 02-B · 1바이트를 썼는데 왜 ListenOverflows가 7인가?

[원본](../results/02-B.txt)에서 의도적으로 차단한 것은 첫 SYN+ACK 한 개다. 제어 규칙 제거 뒤 첫 SYN 재전송과 서버 SYN+ACK가 겹쳤다. 약 1.046초에 SYN+ACK 두 개와 ACK 두 개가 보인다. 큐가 찬 동안 서버로 향한 ACK 포함 세그먼트를 분류했다.

| 최초 SYN 기준 초 | 데이터 없는 ACK | ACK + 데이터 |
|---|---:|---:|
| 1.046~1.047 | 2 | 1 |
| 3.126~3.366 | 1 | 1 |
| 6.566~7.206 | 1 | 1 |
| 합계 | 4 | 3 |

일곱 번 모두 [완료 소켓 생성 시도](https://github.com/torvalds/linux/blob/v5.15/net/ipv4/tcp_minisocks.c#L713-L740)와 [큐 포화 분기](https://github.com/torvalds/linux/blob/v5.15/net/ipv4/tcp_ipv4.c#L1454)를 거칠 수 있다. 관측한 ListenOverflows +7, ListenDrops +7과 일치한다. 두 카운터의 합을 14개 연결로 해석하면 안 된다. 패킷별 커널 경로는 직접 추적하지 않았으므로 대응은 추론이다. 13.126초에 도착한 같은 seq 1:2 다음에 ack 2와 에코가 보인다. Go가 쓴 고유 페이로드는 1바이트다.

tcpdump의 21 captured와 42 received by filter도 서로 다른 집계 단계다. 02-A에서도 14와 28이었다. 루프백에서는 송신과 수신 양쪽이 보일 수 있고 [libpcap의 Linux 처리](https://github.com/the-tcpdump-group/libpcap/blob/master/pcap-linux.c)에서 중복 송신 사본을 걸러낸다. 두 숫자의 차이를 재전송 수나 손실 수로 세면 안 된다.

## 03-A/B · 요청한 8192보다 Send-Q 12288이 큰 이유

[기존 A](../results/03-A.txt) · [기존 B](../results/03-B.txt) · [재측정 원본](../results/socket-check.txt) · [실행 스크립트](../socket-check.sh)

[Linux socket(7)](https://man7.org/linux/man-pages/man7/socket.7.html)은 SO_SNDBUF 요청에 한도를 적용하고 관리 비용을 위해 값을 두 배로 잡는다. 이 환경에서 Java가 읽은 sndbuf와 별도 Python 소켓의 Linux getsockopt 반환값을 함께 확인했다. 실제 Netty 소켓의 [ss -m](https://man7.org/linux/man-pages/man8/ss.8.html) tb와도 대조했다.

| 바이트 | 03-A | 03-B |
|---|---:|---:|
| 애플리케이션 요청 | 524288 | 8192 |
| Java에서 읽은 sndbuf | 212992 | 8192 |
| Linux getsockopt 및 실제 서버 tb | 425984 | 16384 |
| 서버 w, 송신 큐 메모리 비용 | 161280 | 16128 |
| 서버 Send-Q | 122880 | 12288 |
| 서버 notsent | 122880 | 12288 |
| 서버 bytes_sent / bytes_acked | 8192 / 8192 | 8192 / 8192 |
| 수신자 Recv-Q / r / rb | 8192 / 10752 / 16384 | 8192 / 10752 / 16384 |

03-A의 요청은 이 환경에서 212992까지 반영됐다. 03-B에서는 8192 × 2 = 16384 B의 송신 메모리 예산 안에서 w는 16128 B, 아직 보내지 못한 데이터는 12288 B였다. w와 notsent 차이 3840 B는 이 관측에서의 커널 메모리 집계 차이다. 차이 전체를 특정 헤더 크기로 단정할 근거는 없다. 수신 측 rb 16384 역시 현재 수신 가능 창이나 실제 대기 데이터와 같은 값이 아니다.

**세 수치를 합산해도 되는 조건.** 03-B의 서버에서 bytes_sent = bytes_acked = 8192이며 Send-Q = notsent = 12288이다. 수신자는 아직 읽지 않았고 Recv-Q가 8192다. 이 정체 구간에서는 110592 + 12288 + 8192 = 131072로 검산된다. 일반적으로 수신자에 도착했지만 ACK가 아직 돌아오지 않은 바이트는 두 큐에서 동시에 잡힐 수 있다. 송수신 중에 앱과 ss가 다른 순간을 측정한 값도 섞으면 안 된다.

**ACK 번호 해석.** 기존 03-A/B의 ack 8193은 SYN이 차지한 1과 데이터 8192를 포함한다. 마지막 데이터 seq 126977:131073의 끝은 배타적이다. 마지막 ack 131074는 페이로드 131072에 SYN과 FIN 각 1이 더해진 값과 일치한다. 원본 스크립트가 마지막 ACK 한 줄만 남겨 FIN 전후 전체 순서는 그 로그만으로 확정할 수 없다.

## 03-C/D · 96 B가 1999번 더해지고 5번째 쓰기에서 멈춘 이유

[03-C](../results/03-C.txt)에서 2000개 중 하나만 완료됐다. Direct = 1999 × 16384 = 32751616, pending = 1999 × (16384 + 96) = 32943520이다. 차이 191904는 1999 × 96이다. **이 값은 힙 사용량 측정치가 아니다.** [03-F 대조 실험](03-F.md)에서 실제 Entry 크기와 설정 비용을 분리했다.

[03-D](../results/03-D.txt)의 첫 쓰기는 완료됐다. 이후 3개가 쌓이면 49440 B로 high 이하다. 4개가 쌓인 순간 Direct는 65536 B, pending은 65920 B가 된다. 65536을 초과해 5번째 쓰기 이후 생산을 멈췄다. low 32768 미만이 되려면 이 크기의 항목은 1개 이하로 줄어야 한다. 2개는 32960 B다.

완료 리스너 수와 pending 차감은 동일한 순간이 아니다. 03-F에서 release 이후 리스너가 먼저 실행되는 경로를 관측했다. C/D의 peakDirect는 각 생산 tick 직후의 최댓값이므로 tick 내부의 순간 피크나 JVM 전체 RSS를 뜻하지 않는다. D의 4482 ticks 중 2482회는 생산을 건너뛰었다. 이미 만들어 둔 메시지를 폐기한 횟수는 0이다. 수신자는 총 길이를 검사했으며 개별 메시지 내용·순서를 비교하지 않았다.

## 03-E · p99가 줄어도 최대 RTT가 크게 보이는 이유

[9회 요약 로그](../results/03-E.txt)와 [측정 코드](../loadgen/cmd/pressure/rtt.go)를 대조했다. 처음 1875개 표본에서는 정렬 후 ceil(1875 × 0.99) = 1857번째가 p99다. 이보다 뒤에 18개가 남으므로 p99 219.063 µs와 최대 2.506302 ms는 동시에 가능하다.

각 모드에서 회차별 p99의 중앙값은 219.544, 260.194, 227.574 µs다. 12.5% 감소는 (260.194 − 227.574) / 260.194로 계산한 값이다. 개별 RTT 원본이 없어 합친 표본의 p99나 신뢰구간은 복원할 수 없다. 또한 이전 실행은 읽기 재개 전 2초만 측정했고 한 번에 하나의 요청만 보냈다. 과부하 때 요청 수가 감소할 수 있고, 정상 연결 단독 대비 생산 제어의 p99가 항상 높았던 것도 아니다. 첫 회 제어군은 217.574 µs였다.

## 추가 계측 재현

Linux에서 JDK 21, Go, Python 3, ss, unshare가 필요하다. 새 네트워크 네임스페이스에서 기존 03-A/B 서버와 Go 수신자를 차례로 실행한다.

```bash
./gradlew :server:installDist
mkdir -p bin
(cd loadgen && go build -o ../bin/pressure ./cmd/pressure)
sudo bash socket-check.sh
```
