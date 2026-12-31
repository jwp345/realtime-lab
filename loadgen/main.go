package main

import (
	"flag"
	"fmt"
	"io"
	"log"
	"net"
	"time"
)

func check(err error) {
	if err != nil {
		log.Fatal(err)
	}
}

func dial(target string) net.Conn {
	c, err := net.DialTimeout("tcp4", target, 3*time.Second)
	check(err)
	check(c.SetDeadline(time.Now().Add(20 * time.Second)))
	return c
}

func send(c net.Conn, b byte) {
	_, err := c.Write([]byte{b})
	check(err)
}

func receive(c net.Conn, want byte) {
	var v [1]byte
	_, err := io.ReadFull(c, v[:])
	check(err)
	if v[0] != want {
		log.Fatalf("got %d, want %d", v[0], want)
	}
}

func ping(c net.Conn) time.Duration {
	start := time.Now()
	send(c, 42)
	receive(c, 42)
	return time.Since(start)
}

func trial(target string, seconds byte) {
	old := dial(target)
	defer old.Close()
	fmt.Printf("trial=%ds existing=%s warmup=%v\n", seconds, old.LocalAddr(), ping(old))
	send(old, seconds)
	receive(old, seconds)
	start := time.Now()
	fresh := dial(target)
	defer fresh.Close()
	connected := time.Since(start)
	send(fresh, 99)
	fmt.Printf("new=%s connect=%v write_done_at=%v\n", fresh.LocalAddr(), connected, time.Since(start))
	done := make(chan time.Duration, 1)
	go func() {
		receive(fresh, 99)
		done <- time.Since(start)
	}()
	for i := 0; i < int(seconds); i++ {
		time.Sleep(time.Until(start.Add(time.Duration(i)*time.Second + 500*time.Millisecond)))
		at := time.Since(start)
		rtt := ping(old)
		fmt.Printf("existing at=%v rtt=%v\n", at.Round(time.Millisecond), rtt)
	}
	fmt.Printf("new first_echo_at=%v\n", <-done)
}

func main() {
	target := flag.String("target", "127.0.0.1:9000", "lab server")
	flag.Parse()
	trial(*target, 0)
	trial(*target, 10)
}
