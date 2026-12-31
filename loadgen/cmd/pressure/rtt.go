//go:build linux

package main

import (
	"context"
	"fmt"
	"io"
	"log"
	"net"
	"os"
	"runtime/trace"
	"sort"
	"strconv"
	"time"
)

func measure() {
	var compete chan struct{}
	if file := os.Getenv("LAB_TRACE"); file != "" {
		f, err := os.Create(file)
		check(err)
		defer f.Close()
		check(trace.Start(f))
		defer trace.Stop()
		trace.Log(context.Background(), "lab", "reader")
		if os.Getenv("LAB_COMPETE") == "1" {
			compete = make(chan struct{}, 1)
			defer close(compete)
			go func() {
				for range compete {
					trace.WithRegion(context.Background(), "spin", func() {
						start := time.Now()
						for time.Since(start) < time.Millisecond {
						}
					})
				}
			}()
		}
	}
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
	warmCount := 300
	if s := os.Getenv("LAB_WARM"); s != "" {
		warmCount, err = strconv.Atoi(s)
		check(err)
		if warmCount < 0 || warmCount > 4000 {
			log.Fatal("invalid warmup")
		}
	}
	ping := func() time.Duration {
		start := time.Now()
		_, err := c.Write([]byte{42})
		check(err)
		if compete != nil && len(stamps) >= warmCount && (len(stamps)-warmCount+1)%20 == 0 {
			compete <- struct{}{}
		}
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
	for i := 0; i < warmCount; i++ {
		ping()
	}
	if os.Getenv("TRIAL") != "idle" {
		ready, done := make(chan struct{}), make(chan struct{})
		go func() { transfer(ready); close(done) }()
		<-ready
		defer func() { <-done }()
	}
	var samples []time.Duration
	interval := time.Millisecond
	if os.Getenv("LAB_CPU_SLICES") == "1" {
		interval *= 4
	}
	timer := time.NewTicker(interval)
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
