//go:build linux

package main

import (
	"fmt"
	"io"
	"log"
	"net"
	"os"
	"sort"
	"strconv"
	"time"
)

func measure() {
	path := os.Getenv("LAB_TIMELINE")
	type stamp struct{ start, end, rtt int64 }
	var stamps []stamp
	if path != "" {
		stamps = make([]stamp, 0, 4096)
	}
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
		if path != "" {
			end := time.Now()
			elapsed := end.Sub(start)
			stamps = append(stamps, stamp{start.UnixNano(), end.UnixNano(), int64(elapsed)})
			return elapsed
		}
		return time.Since(start)
	}
	warm := 300
	if s := os.Getenv("LAB_WARM"); s != "" {
		warm, err = strconv.Atoi(s)
		check(err)
		if warm < 0 || warm > 4000 {
			log.Fatal("invalid warmup")
		}
	}
	for i := 0; i < warm; i++ {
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
	if path != "" {
		f, err := os.Create(path + "/client")
		check(err)
		for _, s := range stamps {
			_, err = fmt.Fprintln(f, s.start, s.end, s.rtt)
			check(err)
		}
		check(f.Close())
	}
}
