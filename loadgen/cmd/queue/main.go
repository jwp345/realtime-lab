package main

import (
	"fmt"
	"io"
	"log"
	"net"
	"os/exec"
	"time"
)

const target = "127.0.0.1:9000"

var start time.Time

func check(err error) {
	if err != nil {
		log.Fatal(err)
	}
}
func event(format string, args ...any) {
	fmt.Printf("t=%.6fs %s\n", time.Since(start).Seconds(), fmt.Sprintf(format, args...))
}
func command(name string, args ...string) string {
	out, err := exec.Command(name, args...).CombinedOutput()
	if err != nil {
		log.Fatalf("%s: %v %s", name, err, out)
	}
	return string(out)
}
func snapshot() {
	event("listener and probe (state, Recv-Q, Send-Q, local, peer)")
	fmt.Print(command("ss", "-Hltn", "sport = :9000"))
	fmt.Print(command("ss", "-Hnt", "sport = :20002 or dport = :20002"))
}
func fill() func() {
	var held []net.Conn
	for i := 0; i < 11; i++ {
		c, err := net.DialTimeout("tcp4", target, time.Second)
		check(err)
		held = append(held, c)
	}
	event("11 filler connections")
	snapshot()
	return func() {
		for _, c := range held {
			c.Close()
		}
	}
}
func probe() {
	d := net.Dialer{LocalAddr: &net.TCPAddr{IP: net.IPv4(127, 0, 0, 1), Port: 20002}, Timeout: 30 * time.Second}
	begin := time.Now()
	c, err := d.Dial("tcp4", target)
	check(err)
	defer c.Close()
	event("connect returned after %v", time.Since(begin))
	check(c.SetDeadline(time.Now().Add(30 * time.Second)))
	_, err = c.Write([]byte{99})
	check(err)
	event("write returned (1 byte)")
	var buf [1]byte
	_, err = io.ReadFull(c, buf[:])
	check(err)
	if buf[0] != 99 {
		log.Fatal("echo mismatch")
	}
	event("echo verified")
	snapshot()
}
func main() {
	ctrl, err := net.DialTimeout("tcp4", target, time.Second)
	check(err)
	defer ctrl.Close()
	check(ctrl.SetDeadline(time.Now().Add(5 * time.Second)))
	_, err = ctrl.Write([]byte{10})
	check(err)
	var ack [1]byte
	_, err = io.ReadFull(ctrl, ack[:])
	check(err)
	if ack[0] != 10 {
		log.Fatal("boss busy")
	}
	start = time.Now()
	event("boss pause acknowledged")
	release := fill()
	defer release()
	done := make(chan struct{})
	go func() { probe(); close(done) }()
	for _, s := range []int{2, 8, 11} {
		time.Sleep(time.Until(start.Add(time.Duration(s) * time.Second)))
		snapshot()
	}
	<-done
}
