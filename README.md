# Realtime Systems Lab

Java 21 · Netty 4.1.142.Final · Go 1.23 이상

## 03-BI · 별도 JVM에서 고정 도착률로 측정한 브로드캐스트 꼬리 지연

[실험 보고서](docs/03-BI.md) · [재현 코드](kernel_lab/bi/) · [원자료](results/03-BI/) · [사전 계획](docs/03-BG-BI-plan.md)

## 03-BH · pooled 1,000명 처리량과 예열 효과

[실험 보고서](docs/03-BH.md) · [재현 코드](kernel_lab/bh/) · [원자료](results/03-BH/) · [사전 계획](docs/03-BG-BI-plan.md)

## 03-BG · 실제 게시 순서와 누수 단서 보존율

[실험 보고서](docs/03-BG.md) · [재현 코드](kernel_lab/bg/) · [원자료](results/03-BG/) · [사전 계획](docs/03-BG-BI-plan.md)

## 03-BF · 누수 단서 52건의 차이와 CAS 게시 순서

03-BE의 개별 경고에서 게시 순서와 교체 결정을 복원했다. 두 구현에 같은 조건을 재생하고, 작업 제출 순서를 무작위로 바꿔 보존율을 비교했다.

[실험 보고서](docs/03-BF.md) · [재현 코드](kernel_lab/bf/) · [개별 CAS와 누수 경고](results/03-BF/)

## 03-BE · CAS 실패 시 기록을 포기하면 누수 보고서에 무엇이 남을까

원본, refresh, 기록 포기 방식을 TCP 단체 전송과 실제 누수 경고로 비교했다. 접근 순서와 Netty의 중복 보고 억제가 진단 단서에 미치는 영향도 분리했다.

[실험 보고서](docs/03-BE.md) · [재현 코드](kernel_lab/be/) · [성능과 누수 로그](results/03-BE/)

## 03-BD · JFR과 async-profiler로 확인한 스택 캡처 비용과 진단 한계

[실험 보고서](docs/03-BD.md) · [실행 코드](kernel_lab/bd/) · [실측 데이터](results/03-BD/)

## 03-BC · 자연 샘플링과 JVM 재시작에 따른 전송 시간 편차

[실험 보고서](docs/03-BC.md) · [실행 코드](kernel_lab/bc/) · [실측 데이터](results/03-BC/)

## 03-BB · Netty 단체 전송에서 CAS 경쟁과 수신 지연 검증

[실험 보고서](docs/03-BB.md) · [실행 코드](kernel_lab/bb/) · [실측 데이터](results/03-BB/)

## 03-BA · CAS 연속 실패와 워커별 진행

공유 버퍼에서 한 호출이 909번 연속 실패하는 동안 다른 워커는 928건을 시작하고 완료했다. 호출별 지연 분포와 워커별 진행률, 계측 영향을 따로 비교했다.

[실험 보고서](docs/03-BA.md) · [재현 코드](kernel_lab/ba/) · [측정 결과](results/03-BA/)

## 03-AZ · CAS 재시도가 다음 호출에 미치는 영향

같은 버퍼를 공유한 TCP 서버에서 재시도를 겪은 호출은 늘었지만 호출당 실패 횟수는 줄었다. JCStress 동기화 간격과 패자에게만 추가한 스택 캡처로 원인을 검증했다.

[실험 보고서](docs/03-AZ.md) · [재현 코드](kernel_lab/az/) · [측정 로그와 어셈블리](results/03-AZ/)

## 03-AY · TraceRecord 게시와 재시도의 동시성 검증

[실험 보고서](docs/03-AY.md) · [JCStress 코드](kernel_lab/ay/Races.java) · [관측 결과](results/03-AY/summary.csv)

Linux x86_64와 ARM64에서 원본과 refresh 모두 금지된 결과가 없었다. 두 작성자가 경합하는 테스트에서 재시도 비율이 달라지는 현상은 별도로 기록했다.

## 03-AX · Netty 공식 JMH와 공유 추적기 성능 비교

[실험 보고서](docs/03-AX.md) · [20개 조건 요약](results/03-AX/summary.csv) · [벤치마크와 분석기](kernel_lab/ax)

Linux에서 하나의 추적기를 4스레드가 공유할 때 refresh 처리량은 3.70배였다. 사전에 지정한 무경합 7개 조건 모두 5% 회귀 기준을 통과했다.

## 03-AW · record0 성능 실험의 신뢰성 검증

[실험 보고서](docs/03-AW.md) · [사전 검정 계획](kernel_lab/aw/plan.md) · [12쌍 원본 비교](results/03-AW/primary.csv) · [전체 조건](results/03-AW/summary.csv)

추적된 응답 캐시 하나를 공유할 때의 개선은 재현됐다. 자연 샘플링에서는 처리량 개선이 불확실했고, 사용 가능한 CPU와 계측 방식에 따라 개선 폭이 달랐다.

## 03-AV · TCP 응답 캐시에서 record0 재시도 비용과 힌트 호환성

[설계와 실험 결과](docs/03-AV.md) · [측정 요약](results/03-AV/summary.csv) · [스택만 재사용하는 실험 패치](kernel_lab/av/refresh.patch)

힌트 없는 접근만 최적화했을 때 다른 호출에 재시도가 몰렸다. 스택은 재사용하고 힌트는 재평가하는 방식으로 TCP 응답과 호출별 재시도 분포를 비교했다.

## 03-AU · record0의 설계 이력과 TCP 방송 중 CAS 경쟁

[조사 보고서](docs/03-AU.md) · [54회 집계](results/03-AU/summary.csv) · [Netty NIO 실험](kernel_lab/au)

최초 구현부터 교체 시에도 CAS를 수행했다. 8개 클라이언트로 방송할 때 여러 EventLoop에서 부모 버퍼의 추적기가 경쟁하는 경로를 확인했다.

## 03-AT · record0 재시도에서 스택을 한 번만 캡처하기

[실험 보고서](docs/03-AT.md) · [JMH 72회 요약](results/03-AT/summary.csv) · [두 패치와 동시성 검사](kernel_lab/at)

같은 추적기에 4개 스레드가 기록할 때 게시 전 후보 재사용으로 처리량이 3.68배가 됐다. 스레드별 추적기에서는 차이가 거의 없었다. 두 패치 모두 재시도 중 가변 힌트의 관찰 결과가 달라졌다.

## 03-AS · record0의 CAS 실패와 추가 스택 할당

[실험 보고서](docs/03-AS.md) · [두 VM의 결과](results/03-AS/summary.csv) · [실제 ByteBuf 대조군](results/03-AS/views)

같은 추적기에 동시 기록하면 CAS에 실패한 시도에도 스택 캡처 비용이 들었다. 원본 JAR에서 힌트 호출 수와 할당량을 대조하고 pooled ByteBuf 파생 방식별로 추적기 공유 여부를 확인했다.

## 03-AR · record0 설계 이력과 교체 확률 검증

[커밋·이슈·PR 조사](docs/03-AR.md) · [기록 길이별 검산](results/03-AR/probability.csv)

Netty 4.2의 주석과 실제 교체 분기를 대조했다. 길이 8, targetRecords=4일 때 기존 head 교체율은 이론 93.75%, 실측 93.78%였다.

## 03-AQ · 누수 감지 레벨별 TCP 처리량과 꼬리 지연

[실험 보고서](docs/03-AQ.md) · [42개 측정 구간과 중앙값](results/03-AQ/summary.csv)

격리된 Linux VM에서 8,000요청/초와 동시 연결 32개 고부하를 비교했다. PARANOID의 접근 기록 범위를 줄인 대조군도 별도로 측정했다.

## 03-AP · targetRecords=4와 접근 기록 42개

[체인 교체 확률과 할당량](docs/03-AP.md) · [다섯 설정 실측](results/03-AP/summary.csv)

NIO의 핸들러 32개 조건에서 요청당 접근 기록 42개를 만들고 두 버퍼의 종료 직전 평균 12.706개를 보존했다.

## 03-AO · close 구간의 추가 6,304 B

[JFR과 HotSpot 분석](docs/03-AO.md) · [객체별 할당량](results/03-AO/objects.csv)

합성 생성자를 C2로 컴파일하기 전 매개변수 클래스를 처음 로드하며 워커에 124개 객체가 추가로 할당됐다.

## 03-AN · 실제 NIO와 Epoll Echo 서버의 ByteBuf 추적 비용

[실험 보고서](docs/03-AN.md) · [핸들러 수별 결과](results/03-AN/summary.csv) · [재현 코드](kernel_lab/an)

수신 버퍼를 만들 때의 스택 깊이는 고정됐고, 같은 EventLoop에서 전달 핸들러 하나당 응답 생성과 두 버퍼의 종료 스택은 2프레임씩 깊어졌다. PARANOID에서 접근 기록이 워커 할당량에 미치는 영향도 분리했다.

## 03-AM · HotSpot 스택 기록의 1,552바이트 분해

[JOL과 JMH 실험 보고서](docs/03-AM.md) · [객체 크기](results/03-AM/layout.txt) · [깊이별 측정값](results/03-AM/summary.csv)

추적기와 맵 노드 80 B에 생성과 종료 기록이 각각 736 B씩 더해졌다. 둘 중 한 스택이 32프레임 경계를 넘을 때마다 688 B씩 증가했다.

## 03-AL · Netty 4.2 누수 추적의 처리량과 할당량

[JMH 실험 보고서](docs/03-AL.md) · [영문 PR 초안](docs/03-AL-PR.md) · [변경안](kernel_lab/al/netty.patch) · [검증 결과](results/03-AL/summary.csv)

기존 open()을 유지하고 trackAndClose()로 표본 생성과 종료 비용을 측정했다. SIMPLE은 12.13 B/op, PARANOID는 1,552 B/op였다. 별도 실험에서 종료 스택 기록의 영향을 분리했다.

## 03-AK · 독립 Ubuntu VM에서 Netty 4.1·4.2 첫 표본 비용 검증

[실험 보고서와 기여 후보](docs/03-AK.md) · [실측 결과](results/03-AK/summary.txt) · [벤치마크 반환값 검증](results/03-AK/benchmark.txt)

기본 무작위 누수 추적에서 첫 표본 할당 중앙값은 825µs와 950µs였다. Netty의 기존 open 벤치마크는 공통 설정에서 추적이 꺼져 131,072회 모두 null을 반환했다.

## 03-AJ · Netty 첫 누수 추적 표본과 4~5ms 지연

[실험 보고서](docs/03-AJ.md) · [검증 결과](results/03-AJ.txt)

외부 추적 없이 88회 측정했다. 누수 추적에 처음 선택되는 수신 버퍼를 바꾸자 지연도 그 요청으로 이동했다. 클래스 초기화 조건을 나눠 재현한 4~5ms 요청 두 건에서 할당 시간이 RTT의 96%를 넘었다.

## 03-AI · 계측을 켜면서 RTT와 Go 복귀 시간 비교

[실험 보고서](docs/03-AI.md) · [28회 결과](results/03-AI.csv) · [검증 결과](results/03-AI.txt)

52,834건을 측정했다. 커널 추적에 Go와 커널 내부 계측을 더했을 때 epoll 반환부터 read 진입까지의 중앙값이 네 블록 모두 45µs 늘었다. 기본 RTT 측정만 남긴 상태에서도 최대 4.754ms가 관측됐다.

## 03-AH · Go 스케줄러의 지연과 uprobe 계측 시간 구분하기

[실험 보고서](docs/03-AH.md) · [검증 결과](results/03-AH-summary.txt)

기존 getp 열은 pidleget 진입 전까지의 경과 시간이다. 같은 계측 지점을 유지한 재실험에서 149µs 중 147µs가 첫 명령의 단일 실행 처리 구간에 있었다. 기존 134µs 사건에는 이 내부 기록이 없다.

## 03-AG · Windows CPU 경쟁이 줄었을 때 같은 실험 반복

[실험 보고서](docs/03-AG.md) · [CPU 점유 집계](results/03-AG-load.csv) · [실측 로그](results/03-AG.txt)

이전 732µs 지연에서 WSL이 연속 648µs 동안 CPU 배정을 기다렸다. 그동안 Windows 논리 CPU 12개 모두 유휴 시간이 0이었다. 같은 WSL CPU에 경쟁 작업을 둔 재측정 3회의 최대 공백은 96µs였다.

## 03-AF · Windows가 WSL 가상 CPU를 실행하지 않은 구간을 ETW로 확인

[실험 보고서](docs/03-AF.md) · [실측 로그](results/03-AF.txt)

동시 추적 11,245건 중 가장 긴 epoll→read 공백은 732µs였다. 시계 오차를 반영해도 최소 600.647µs가 Windows에서 해당 가상 CPU 스레드가 실행되지 않은 시간과 겹쳤다.

## 03-AE · netpoll 복귀 뒤 sched.lock 경합 검사

[실험 보고서](docs/03-AE.md) · [실측 로그](results/03-AE.txt)

스케줄러 락 획득 경로 22,750회를 추적했다. 첫 획득 실패 분기는 관측되지 않았고, 추가 검증에서는 성공 분기 5,685회를 직접 확인했다.

## 03-AD · Windows 호스트와 WSL의 Go 지연을 함께 측정

[실험 보고서](docs/03-AD.md) · [실측 로그](results/03-AD.txt)

Hyper-V VP 카운터와 Go 표식을 동기화했다. 495µs 공백을 감싼 호스트 표본 범위는 1.524ms로, 개별 가상 CPU 중단을 판정하기에는 해상도가 부족했다.

## 03-AC · epoll 복귀부터 read 재시도까지 Go 실행 경로 분해

[실험 보고서](docs/03-AC.md) · [실측 로그](results/03-AC.txt)

원본 Go 실행 파일의 8개 지점을 추적했다. 11,263건의 구간 합을 검산했고 가장 긴 306µs 중 283µs는 netpollready 진입과 netpoll 복귀 사이였다.

## 03-AB · 원본 Go 클라이언트에서 1ms 지연이 생기는 구간

[실험 보고서](docs/03-AB.md) · [실측 로그](results/03-AB.txt)

원본 소스로 22,840건을 더 측정했다. 824µs의 OS 스레드 실행 대기와 epoll 복귀 후 read 재시도까지의 1,096µs 공백은 서로 다른 사례였다.

## 03-AA · 03-P의 Go 코드가 1173번 지연을 반복하는가

[실험 보고서](docs/03-AA.md) · [실측 로그](results/03-AA.txt)

당시 소스로 4조건 22,082건을 재측정했다. 원본 D2의 1173번 수신은 55~61µs였고 버퍼 재사용, GC 중지, 부하 연결 제거로 1ms급 차이가 나타나지 않았다.

## 03-Z · epoll 준비 목록 등록부터 Go의 이벤트 회수까지

[실험 보고서](docs/03-Z.md) · [실측 로그](results/03-Z.txt)

단일 P 경쟁 184건 모두 커널 콜백이 끝난 뒤 reader를 깨운 poll이 시작됐다. 추적 주기를 늘려도 중앙값 약 943µs의 간격이 남았다.

## 03-Y · 512번째 요청에서 Worker가 CPU를 썼나, 락을 기다렸나

[실험 보고서](docs/03-Y.md) · [실측 로그](results/03-Y.txt)

기본 JVM 두 번 모두 512번째에 Worker의 컴파일 정책 진입이 78회였다. futex는 전부 깨우기였고 측정한 Mutex 경합 경로는 0~2µs였다.

## 03-X · Go가 응답을 수거한 epoll 호출은 언제 시작됐나

[실험 보고서](docs/03-X.md) · [실측 로그](results/03-X.txt)

단일 P 경쟁 표본 91건 모두 spin이 끝난 뒤 수신 고루틴을 깨운 poll이 시작됐다. 응답부터 호출까지 중앙값은 950.927µs, 호출 자체는 1.380µs였다.

## 03-W · 512번째 요청 주변의 HotSpot 컴파일 큐

[실험 보고서](docs/03-W.md) · [실측 로그](results/03-W.txt)

Netty 컴파일을 제외해도 지연이 남았다. 큐 길이에 따른 임계값 상승을 줄이자 컴파일 요청이 256회 부근에 집중됐고 512회 지연이 사라졌다.

## 03-V · 응답이 캡처된 뒤 Go는 어디서 기다렸나

[실험 보고서](docs/03-V.md) · [실측 로그](results/03-V.txt)

1ms CPU 경쟁을 넣자 GOMAXPROCS=1에서 수신 중앙값이 954µs로 늘었다. 대부분은 수신 고루틴이 Runnable로 바뀌기 전이었다.

## 03-U · 워밍업을 바꿔도 누적 512번째가 느릴까

[실험 보고서](docs/03-U.md) · [실측 로그](results/03-U.txt)

워밍업을 100~400회로 옮겨도 기본 JVM의 누적 512번째 RTT는 569~651µs였다. 인터프리터에서는 165~207µs로 줄었다.

## 03-T · Producer 생성과 첫 WaterMark 콜백

[실험 보고서](docs/03-T.md) · [실측 로그](results/03-T.txt)

공유 Worker에서 초기화와 상태 문자열을 미리 실행하자 Producer 생성은 약 3.6 ms에서 9 µs로, 최초 상태 문자열 구성은 약 2.1 ms에서 10 µs로 줄었다.

## 03-S · 두 번째 ACK와 SRTT의 관계

[실험 보고서](docs/03-S.md) · [실측 로그](results/03-S.txt)

첫 4096 B에는 quick=1, 다음에는 quick=0이었다. 두 번째 ACK가 지연되면 SRTT가 6~7.5 ms까지 올랐다. 즉시 읽은 대조군은 13~14 µs였다.

## 03-R · FIN 뒤 8192가 왜 8191로 바뀌나

[실험 보고서](docs/03-R.md) · [실측 로그](results/03-R.txt)

읽기를 완료해 창을 다시 연 뒤 송신만 종료했다. FIN은 시퀀스 한 칸을 사용하고 Linux는 이전에 광고한 창의 오른쪽 경계를 유지했다.

## 03-Q · 데이터가 모두 도착해도 왜 ss에 d2가 보일까

[실험 보고서](docs/03-Q.md) · [실측 로그](results/03-Q.txt)

두 번째 Zero Window Probe까지 수신 소켓 d가 2로 증가했다. ACK 제한을 해제해도 d는 그대로였고 전체 128 KiB를 읽었다.

## 03-P · 정상 연결의 6 ms 지연은 어디에서 생겼나

[실험 보고서](docs/03-P.md) · [실측 로그](results/03-P.txt)

24회 43944건을 요청별로 대조했다. 공유 Worker에서 첫 통계 문자열 구성과 최대 RTT가 6회 모두 겹쳤다. Worker 분리, 통계 생략, 문자열 결합 사전 실행으로 원인을 구분했다.

## 03-O · sk_forward_alloc 256 → 3072 B

[실험 보고서](docs/03-O.md) · [실측 로그](results/03-O.txt)

03-G의 강제 재시도에서 부족분 1024 B가 두 번 발생했다. 3072 B와 3073 B 경계에서 두 번째 4096 B 회계 단위가 추가되는 것도 확인했다.

## 03-N · 두 번째 프로브에만 ACK가 없었던 이유

[실험 보고서](docs/03-N.md) · [실측 로그](results/03-N.txt)

tcp_invalid_ratelimit을 바꿔 20개 프로브를 비교했다. 생략된 응답은 제한 시간의 기준점을 갱신하지 않았다.

## 03-M · RTO 21·22틱과 실제 프로브 간격

[실험 보고서](docs/03-M.md) · [실측 로그](results/03-M.txt)

Netty 연결 3개의 프로브 15개에서 SRTT와 RTTVAR로 계산한 RTO가 커널 값과 일치했다. 같은 840 ms 요청도 타이머 휠 위치에 따라 약 870·880·920 ms가 됐다.

## 03-L · Zero Window Probe와 Keepalive 구분

[실험 보고서](docs/03-L.md) · [실측 로그](results/03-L.txt)

두 경우 모두 seq=8192, ACK 플래그, 페이로드 0 B였다. 직전 상대 창, 송신 대기열과 TCPWinProbe·TCPKeepAlive 카운터로 원인을 구분했다.

## 03-K · WRITE_SPIN_COUNT의 의미는 Transport마다 같을까?

[버전 비교·변경 이력·Javadoc 수정안](docs/03-K.md) · [실측 로그](results/03-K.txt) · [실험 코드](server/src/spin/java/lab/spin/Spin.java)

4.1.142.Final과 4.2.22.Final의 NIO·epoll TCP는 spin=16이어도 첫 전송에 0을 주입하자 한 번만 시도했다. NIO 메시지 대조군은 spin=3에서 두 메시지에 총 6번 시도했다.

## 03-J · 쓰기 재시도, OP_WRITE와 EPOLLOUT

[커널·JDK·Netty 경로](docs/03-J.md) · [실측 타임라인](results/03-J.txt) · [계측 서버](server/src/probe/java/lab/probe/WriteReadiness.java)

128 KiB에서 spin 16과 1은 각각 2회와 10회의 doWrite로 동일한 10번의 write를 수행했다. 32 KiB 조건에서는 isWritable()이 true여도 EAGAIN이 발생했다.

## 03-I · 읽기 재개와 창 갱신 ACK 유실

[커널 경로와 시각 검산](docs/03-I.md) · [결과](results/03-I.txt) · [실험](kernel_lab/resume.py)

4095 B까지는 수신 SKB 두 개가 유지됐고 4096 B에서 하나가 해제되며 창이 열렸다. 8192 B 갱신 ACK를 하나 잃자 다음 프로브로 약 1.38초 뒤 데이터가 다시 도착했다.

## 03-H · 수신 메모리가 5632 B 남았을 때 왜 창은 0인가

[계산 과정과 세 조건 비교](docs/03-H.md) · [원본](results/03-H.txt) · [헤더 검증](kernel_lab/window.py)

수신 메모리 여유 5632 B가 이 커널에서 창 계산용 2816 B로 환산됐다. 수신 MSS 4096 B보다 작았고 기존에 광고한 창도 소진됐다. 수신 버퍼 요청을 4·8·16 KiB로 바꿔 계산한 창과 TCP 헤더를 비교했다.

## 03-G · SKB당 1280 B와 송신 큐의 256 B 여유

[커널 경로와 검산](docs/03-G.md) · [원본](results/03-G.txt) · [계측 도구](kernel_lab/probes.py)

빈 SKB에 이미 1280 B가 잡혔다. 송신 한도에 256 B만 남아도 직접 쓰기는 4096 B를 더 받아들였다. 쓰기 가능 통지의 조건과 실제 할당 검사가 다르다.

**측정값 읽기** · [01~03-E 재검토와 커널 큐 추가 측정](docs/measurement-review.md)에서 연결 개수와 바이트, 설정값과 할당량, p99와 최대 지연의 차이를 비교한다.

## 03-F · 108 KiB가 남았는데 왜 pending은 131,168 B일까?

[상세 분석과 재현 절차](docs/03-F.md) · [측정 원본](results/03-F.txt) · [계측 코드](server/src/probe/java/lab/probe/Fragmentation.java)

같은 128 KiB를 다섯 크기로 나눠 썼다. 수신 정지 중 남은 데이터는 모두 110,592 B였지만 Netty의 pending은 115,360~442,368 B였다. 실제 Entry는 기본 JVM에서 64 B, 압축 참조와 압축 클래스 포인터를 끄면 96 B였다. Netty는 두 경우 모두 기본 비용 96 B를 적용했다.

## 03-E · 느린 연결 하나가 같은 Worker의 정상 연결에 미친 영향

[9회 측정 로그](results/03-E.txt) · 03-A의 빌드 후 `sudo bash pressure.sh 03-E`. 매번 새 JVM에서 9002번 에코 연결과 9001번 느린 연결이 같은 NIO Worker 한 개를 공유한다. 기준군은 에코 연결만 사용한다. 300회 워밍업 후 2초 동안 1ms 주기로 1바이트 에코의 쓰기 시작부터 읽기 완료까지 측정했다. 조건 순서를 회전했다.

| 조건 | 1회 p99 (µs) | 2회 | 3회 | 회차별 p99의 중앙값 |
|---|---:|---:|---:|---:|
| 정상 연결 단독 | 219.063 | 219.544 | 225.234 | 219.544 |
| 03-C 계속 생산 | 247.714 | 260.194 | 264.324 | 260.194 |
| 03-D 생산 대기 | 217.574 | 227.574 | 232.663 | 227.574 |

세 차례 모두 계속 생산할 때 p99가 가장 높았다. 생산 제어 시 중앙값은 약 12.5% 낮았지만 최대 RTT는 여전히 4.84~6.49ms였다. 생산 제어로 할당과 쓰기 호출 수도 줄었으므로 메모리 적체만의 효과로 해석할 수 없다.

각 실행에서 1834~1913개 RTT를 오름차순 정렬하고 ceil(0.99 × 표본 수)번째를 택했다. 응답을 기다리는 동안 밀린 tick은 생략될 수 있다. WSL2 루프백, 짧은 워밍업, 느린 연결 한 개, 수신 재개 전 구간만 관측한 결과다. 운영 환경의 지연 보장이나 수신 재개 후 밀린 쓰기를 처리하는 비용은 평가하지 않았다.

## 03-D · 생성 전에 isWritable()을 확인하면?

[실측 로그](results/03-D.txt) · 03-C의 조건에서 1ms마다 채널 상태를 확인해 쓰기가 가능한 경우에만 다음 버퍼를 만들었다. 전송 횟수는 그대로 유지했다.

| 지표 | 03-C 계속 생산 | 03-D 생산 대기 |
|---|---:|---:|
| 관측 최대 Direct 바이트 | 32,751,616 | 65,536 |
| 최대 pending 바이트 | 32,943,520 | 65,920 |
| 연결부터 전체 수신까지 | 2.596초 | 4.503초 |
| 수신 바이트 | 32,768,000 | 32,768,000 |

03-D는 5번째 쓰기 후 버퍼 4개만 대기했다. 수신 재개 후에도 1ms당 1개씩 만들어 완료 시점은 늦어졌다. 이 설계는 생산을 늦출 수 있는 부하를 가정한다. 별도 무제한 큐에 이미 만든 메시지를 보관하면 적체 위치만 달라질 수 있다. `sudo bash pressure.sh 03-D`

## 03-C · writable=false 이후에도 계속 쓰면?

[실측 로그](results/03-C.txt) · 2.5초간 읽기를 보류한 한 연결에 1ms마다 16 KiB씩 최대 2000번 썼다. 전용 unpooled 할당기를 사용해 매 tick 직후 살아 있는 Direct 버퍼 용량을 측정했다. JVM 전체 메모리나 OS RSS와는 다르다.

| 쓰기 횟수 | 완료 수 | Direct 바이트 |
|---:|---:|---:|
| 500 | 1 | 8,175,616 |
| 1000 | 1 | 16,367,616 |
| 1500 | 1 | 24,559,616 |
| 2000 | 1 | 32,751,616 |

writable=false 이후에도 쓰기가 계속 큐에 들어갔다. 마지막에는 1999개 버퍼가 남았다. 수신 재개 후 32,768,000바이트가 모두 도착했고 할당기 사용량은 0으로 돌아왔다. 이 실행에서 확인한 것은 적체이며 OOM이나 메모리 누수는 시험하지 않았다. `sudo bash pressure.sh 03-C`

## 03-B · 128 KiB 중 실제로 어디에 얼마나 남았을까?

[실측 로그](results/03-B.txt) · 03-A와 같은 메시지로 SO_SNDBUF 요청값만 8192로 줄였다. flush가 즉시 돌아와도 Future는 미완료였다. 읽기가 중단된 동안 0.8초의 Netty 스냅샷과 약 1초의 ss를 비교했다.

| 위치 | 바이트 | 관측값 |
|---|---:|---|
| 수신 커널 | 8192 | Recv-Q |
| 송신 커널 | 12288 | 이 재측정에서 Send-Q와 notsent 일치 |
| Netty | 110592 | 현재 ByteBuf의 readableBytes |
| 합계 | 131072 | 원래 메시지 크기 |

Netty가 소켓에 쓴 20480바이트와 위 두 커널 큐의 합이 일치했다. 여기서 totalPendingWriteBytes는 131168이었다. 부분 쓰기 중에도 원래 메시지 크기와 항목 비용 96바이트를 포함하므로 잔여 페이로드 계산에 쓰면 중복된다. 이 값은 watermark 판단에 쓰인다.

수신 재개 후 Future 성공과 writable=true를 관측했다. 리스너가 실행되는 시각은 스케줄링에 따라 상대 읽기 로그보다 늦을 수도 있다. 재현 명령은 `sudo bash pressure.sh 03-B`다. [추가 계측](results/socket-check.txt)에서 세 항목의 합이 맞는 조건을 확인했다. 임의 시점의 두 커널 큐를 단순 합산하면 중복될 수 있다.

## 03-A · Future가 성공하면 상대가 읽었을까?

[실측 로그](results/03-A.txt) · 128 KiB를 한 번 쓰고 Go 수신자는 2초간 읽지 않았다. 로그의 앱 시각은 Unix ms, tcpdump는 Unix 초다. 같은 호스트에서 측정했다.

- write 직후 미완료였고 flush 중 Future가 성공했다. 약 47ms 뒤 수신자가 ack 8193, win 0을 보냈다. 이때 확인된 데이터는 8 KiB다.
- 약 1초에 수신 Recv-Q는 8 KiB, 송신 Send-Q는 120 KiB였다. Send-Q에는 아직 보내지 못한 데이터도 포함된다.
- 성공 약 1.962초 뒤 첫 읽기가 시작됐고 총 131072바이트를 받았다. 마지막 데이터 패킷도 Future 성공 뒤에 관측됐다.

이 TCP 채널에서는 [NioSocketChannel](https://netty.io/4.1/xref/io/netty/channel/socket/nio/NioSocketChannel.html)이 소켓에 쓴 만큼 [ChannelOutboundBuffer](https://netty.io/4.1/xref/io/netty/channel/ChannelOutboundBuffer.html)에서 차감하고 메시지를 다 쓰면 promise를 성공시킨다. 전체 TCP ACK나 상대 앱 처리를 보장하지 않는다. 완료 지점을 구분하려고 write와 flush를 분리했다.

### 03 시리즈 재현

Linux에서 JDK 21, Go, iproute2, tcpdump, unshare가 필요하다. 새 네트워크 네임스페이스의 루프백만 사용한다. 빌드 후 실험 번호를 바꿔 실행한다.

```bash
./gradlew :server:test :server:installDist
mkdir -p bin
(cd loadgen && go build -o ../bin/pressure ./cmd/pressure)
sudo bash pressure.sh 03-A
```

## 실험 02-B — 클라이언트만 연결을 완료할 수 있을까?

**가설** · 서버가 SYN을 받고 최종 ACK를 처리하기 전에 큐가 가득 차면 클라이언트의 연결과 쓰기가 성공해도 서버는 SYN-RECV에 머무를 수 있다.

02-A와 같은 환경에서 순서를 바꿨다. netem을 지원하지 않는 커널이라 새 네트워크 네임스페이스의 INPUT에서 포트 9000 → 20002의 첫 SYN+ACK 한 개를 의도적으로 버렸다. 서버의 SYN-RECV를 확인한 뒤 대기열을 11개로 채우고 바로 규칙을 제거했다. 이후 ACK와 데이터에는 손실을 주입하지 않았다. 첫 SYN+ACK는 tcpdump에는 보이며, 실제 차단 건수는 iptables 카운터에서 확인했다.

| Boss 중단 확인 이후 | [소켓·패킷·카운터 기록](results/02-B.txt) |
|---|---|
| 0.010초 | LISTEN Recv-Q 11, 첫 응답 차단 해제 |
| 1.048초 | Go의 Dial이 성공하고 1바이트 Write도 반환 |
| 2초와 8초 | 20002 클라이언트는 ESTAB, Send-Q 1바이트. 9000 서버는 같은 연결에 SYN-RECV |
| 11초 | LISTEN Recv-Q가 0이 된 뒤에도 양쪽 상태 차이와 미확인 1바이트가 유지됨 |
| 13.129초 | 에코 내용 일치. 양쪽 ESTAB, 클라이언트 Send-Q 0 |

**무엇이 복구를 촉발했나?** 최초 SYN 기준 1.047초에 보낸 데이터와 같은 `seq 1:2`가 3.366초, 6.566초, 13.126초에 다시 보인다. 마지막 전송 직후 서버가 처음으로 `ack 2`를 보내고 에코를 반환했다. 큐가 빈 상태에서 데이터에 포함된 ACK로 연결 수립이 진행되는 [커널 처리 경로](https://github.com/torvalds/linux/blob/v5.15/net/ipv4/tcp_minisocks.c#L712-L740)와 일치한다. 개별 커널 함수 호출은 추적하지 않았다.

**결론** · 02-A에서는 연결 자체가 늦어졌고 여기서는 쓰기 반환 뒤 약 12.08초간 응답이 없었다. TCP 연결만 확인하는 점검은 이 상황을 놓칠 수 있다. 이 실험은 상태 차이를 재현하기 위해 첫 응답을 의도적으로 차단했으므로 자연 발생 빈도는 알 수 없다.

**재현** · 아래 02-A 빌드 후 iptables가 있는 Linux에서 `sudo bash queue.sh 02-B`를 실행한다. tcp_abort_on_overflow=0 환경에서 측정했다. 이 환경의 ss 포트 필터가 SYN-RECV 행을 누락해 전체 TCP 목록에서 테스트 포트를 골랐다.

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
