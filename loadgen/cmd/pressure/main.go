//go:build linux

package main

import (
	"fmt"
	"io"
	"log"
	"net"
	"syscall"
	"time"
)

func check(err error) {
	if err != nil {
		log.Fatal(err)
	}
}

func main() {
	d := net.Dialer{Timeout: 3 * time.Second, LocalAddr: &net.TCPAddr{IP: net.IPv4(127, 0, 0, 1), Port: 20003},
		Control: func(_, _ string, c syscall.RawConn) error {
			var sockErr error
			err := c.Control(func(fd uintptr) {
				sockErr = syscall.SetsockoptInt(int(fd), syscall.SOL_SOCKET, syscall.SO_RCVBUF, 8192)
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
	time.Sleep(2 * time.Second)
	fmt.Println(time.Now().UnixMilli(), "first read")
	n, err := io.CopyN(io.Discard, c, 128*1024)
	check(err)
	fmt.Println(time.Now().UnixMilli(), "bytes read", n)
}
