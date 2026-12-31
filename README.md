# Realtime Systems Lab

느린 수신자 한 명이 정상 클라이언트의 p99 응답 시간과 서버 메모리에 미치는 영향을 측정하는 실습 프로젝트다.

## 시작하기

IntelliJ IDEA에서 이 폴더를 열고 Gradle JVM을 JDK 21로 선택한다. 서버는 Java 21, Netty Transport 4.1.142.Final, Gradle Wrapper 8.14.3을 사용한다. 부하 발생기는 Go 표준 라이브러리만 사용한다.

프로젝트 루트에서 PowerShell로 실행한다.

```powershell
.\dev.ps1 check
.\dev.ps1 server
.\dev.ps1 loadgen
```

check는 양쪽 테스트와 빌드를 실행한다. 나머지 두 명령은 현재 준비 메시지를 출력하고 종료한다. 포트를 열거나 트래픽을 보내지 않는다. 테스트는 Netty EmbeddedChannel과 Go net.Pipe를 사용한다.

이 PC에서는 dev.ps1이 기존 Corretto 21과 프로젝트 기준 `../../work/go/bin/go.exe`에 있는 Go 1.27.5를 찾는다. 폴더를 옮기면 JAVA_HOME에 JDK 21을 지정하고 PATH에서 Go 1.23 이상을 사용할 수 있게 한다.

## 첫 구현 목표

1. `server/src/main/java/lab/server/Main.java`에서 127.0.0.1:9000에 바인딩하고 받은 바이트를 돌려준다.
2. `loadgen/main.go`에서 클라이언트 한 개로 고정 길이 메시지를 보내고 원본과 비교한다. TCP에서는 한 번의 읽기로 전체 메시지를 얻는다는 보장이 없으므로 io.ReadFull을 고려한다.
3. 이후 서버가 일정 주기로 데이터를 보내도록 확장한다. 정상 수신자만 있는 경우와 한 명이 읽기를 멈춘 경우를 비교한다. 송신 주기, 메시지 크기, 연결 수를 고정하고 p99, 대기 바이트, Direct Memory 사용량을 기록한다.
