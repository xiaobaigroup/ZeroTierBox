package main

import (
	"fmt"
	"log"
	"net"
	"time"
)

func main() {
	address := ":9994"
	// 解析 UDP 地址
	udpAddress, err := net.ResolveUDPAddr("udp", address)
	if err != nil {
		log.Fatal(err)
	}

	// 创建 UDP 套接字
	conn, err := net.ListenUDP("udp", udpAddress)
	if err != nil {
		log.Fatal(err)
	}
	defer conn.Close()
	fmt.Println("Server is listening on", address)
	go startUdp(conn)
	for {
		send()
		time.Sleep(3 * time.Second)

	}
}
func send() {
	// 解析 UDP 地址
	udpAddress := &net.UDPAddr{
		IP:   net.ParseIP("127.0.0.1"),
		Port: 9994,
	}
	// 创建 UDP 套接字
	conn, err := net.DialUDP("udp", &net.UDPAddr{
		IP:   net.ParseIP("127.0.0.1"),
		Port: 3000,
	}, udpAddress)
	if err != nil {
		log.Fatal(err)
	}
	defer conn.Close()

	// 发送消息
	message := []byte("Hello, UDP Server!")
	_, err = conn.Write(message)
	if err != nil {
		log.Fatal(err)
	}
}
func startUdp(conn *net.UDPConn) {
	// 监听 UDP 地址和端口

	// 创建缓冲区来接收数据
	buffer := make([]byte, 1024)

	for {
		// 接收数据
		n, addr, err := conn.ReadFromUDP(buffer)
		if err != nil {
			log.Fatal(err)
		}

		// 打印接收到的消息
		fmt.Printf("Received %s from %s\n", string(buffer[:n]), addr)
	}

}
