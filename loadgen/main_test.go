package main

import (
	"net"
	"testing"
)

func TestInMemoryConnection(t *testing.T) {
	client, server := net.Pipe()
	defer client.Close()
	defer server.Close()
	if client.LocalAddr() != server.RemoteAddr() {
		t.Fatal("unexpected pipe endpoints")
	}
}
