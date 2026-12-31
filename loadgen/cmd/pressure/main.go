//go:build linux

package main

import (
	"fmt"
	"io"
	"log"
	"net"
	"os"
	"strconv"
	"syscall"
	"time"
)

func check(err error) {
	if err != nil {
		log.Fatal(err)
	}
}

func main() {
	if os.Getenv("MEASURE_RTT") != "" {
		measure()
		return
	}
	transfer(nil)
}

func transfer(ready chan struct{}) {
	rcv := 8192
	if v := os.Getenv("LAB_RCVBUF"); v != "" {
		var err error
		rcv, err = strconv.Atoi(v)
		check(err)
		if rcv < 4096 || rcv > 16384 {
			log.Fatal("outside the lab range")
		}
	}
	d := net.Dialer{Timeout: 3 * time.Second, LocalAddr: &net.TCPAddr{IP: net.IPv4(127, 0, 0, 1), Port: 20003},
		Control: func(_, _ string, c syscall.RawConn) error {
			var sockErr error
			err := c.Control(func(fd uintptr) {
				sockErr = syscall.SetsockoptInt(int(fd), syscall.SOL_SOCKET, syscall.SO_RCVBUF, rcv)
			})
			if err != nil {
				return err
			}
			return sockErr
		}}
	c, err := d.Dial("tcp4", "127.0.0.1:9001")
	check(err)
	defer c.Close()
	check(c.SetDeadline(time.Now().Add(15 * time.Second)))
	fmt.Println(time.Now().UnixMilli(), "connected; holding reads")
	if ready != nil {
		close(ready)
	}
	bulk := os.Getenv("TRIAL") == "03-C" || os.Getenv("TRIAL") == "03-D"
	if bulk {
		time.Sleep(2500 * time.Millisecond)
	} else {
		time.Sleep(2 * time.Second)
	}
	fmt.Println(time.Now().UnixMilli(), "first read")
	if bulk {
		n, err := io.Copy(io.Discard, c)
		check(err)
		fmt.Println(time.Now().UnixMilli(), "bytes read", n)
		if n != 2000*16384 {
			log.Fatal("unexpected payload size")
		}
		return
	}
	n, err := io.CopyN(io.Discard, c, 128*1024)
	check(err)
	fmt.Println(time.Now().UnixMilli(), "bytes read", n)
}
