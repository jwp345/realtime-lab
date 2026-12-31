//go:build linux

package main

import (
	"fmt"
	"io"
	"log"
	"net"
	"os"
	"sort"
	"time"
)

func measure() {
	c, err := net.DialTimeout("tcp4", "127.0.0.1:9002", 3*time.Second)
	check(err)
	defer c.Close()
	check(c.SetDeadline(time.Now().Add(15 * time.Second)))
	ping := func() time.Duration {
		start := time.Now()
		_, err := c.Write([]byte{42})
		check(err)
		var buf [1]byte
		_, err = io.ReadFull(c, buf[:])
		check(err)
		if buf[0] != 42 {
			log.Fatal("echo mismatch")
		}
		return time.Since(start)
	}
	for i := 0; i < 300; i++ {
		ping()
	}
	if os.Getenv("TRIAL") != "idle" {
		ready, done := make(chan struct{}), make(chan struct{})
		go func() { transfer(ready); close(done) }()
		<-ready
		defer func() { <-done }()
	}
	var samples []time.Duration
	timer := time.NewTicker(time.Millisecond)
	defer timer.Stop()
	start := time.Now()
	for range timer.C {
		if time.Since(start) >= 2*time.Second {
			break
		}
		samples = append(samples, ping())
	}
	sort.Slice(samples, func(i, j int) bool { return samples[i] < samples[j] })
	pct := func(p int) time.Duration { return samples[(p*len(samples)+99)/100-1] }
	fmt.Printf("%d n=%d p50=%v p99=%v max=%v\n", time.Now().UnixMilli(), len(samples), pct(50), pct(99), pct(100))
}
