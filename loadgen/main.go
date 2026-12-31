package main

import (
	"flag"
	"fmt"
)

func main() {
	target := flag.String("target", "127.0.0.1:9000", "TCP server address")
	flag.Parse()
	// TODO: Connect one client and verify an echoed message.
	fmt.Printf("Load generator scaffold ready. Target %s, no connection opened.\n", *target)
}
