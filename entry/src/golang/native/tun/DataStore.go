package tun

import (
	"fmt"
	"log"
	"os"
	"path/filepath"
	"strings"

	"github.com/xiaobai/zeroTier/native/constants"
)

var DataStoreTAG = "DataStore"

type DataStore struct {
	fileDir      string
	customPlanet bool
}

func (d *DataStore) OnDataStorePut(name string, buffer []byte, secure bool) int {
	log.Println(DataStoreTAG, "Writing File: "+name+", to: ", d.fileDir)
	if d.hookPlanetFile(name) {
		return 0
	}
	path := filepath.Join(d.fileDir, name)
	if strings.Contains(name, "/") {
		dir := name[:strings.LastIndex(name, "/")]
		dir = filepath.Join(d.fileDir, dir)
		err := os.MkdirAll(dir, 0755)
		if err != nil {
			fmt.Println("Error creating directory:", err, dir)
			return -1
		}
	}
	file, err := os.Create(path)
	if err != nil {
		fmt.Println("Error creating file:", err)
		return -1
	}
	defer file.Close()
	_, err = file.Write(buffer)
	if err != nil {
		fmt.Println("Error writing to file:", err)
		return -1
	}
	fmt.Println("writing to file finished")
	return 0
}
func (d *DataStore) OnDataStoreGet(name string, buffer []byte) int64 {
	if d.hookPlanetFile(name) {
		name = constants.FILE_CUSTOM_PLANET
	}
	log.Println(DataStoreTAG, "OnDataStoreGet: ", name)
	path := filepath.Join(d.fileDir, name)
	if strings.Contains(name, "/") {
		_, err := os.Stat(path)
		if os.IsNotExist(err) {
			return 0
		}
	}
	file, err := os.Open(path)
	if err != nil {
		fmt.Println("Error open file:", err)
		return -1
	}
	defer file.Close()

	count, err := file.Read(buffer)
	if err != nil {
		return -2
	}
	return int64(count)
}
func (d *DataStore) OnDelete(name string) int {
	log.Println(DataStoreTAG, "Deleting File: ", name)
	// 保护自定义 Planet 文件
	if d.hookPlanetFile(name) {
		return 0
	}
	var deleted = false
	path := filepath.Join(d.fileDir, name)
	if strings.Contains(name, "/") {
		_, err := os.Stat(path)
		if os.IsNotExist(err) {
			deleted = true
		} else {
			err := os.Remove(path)
			deleted = err == nil
		}
	}
	if deleted {
		return 1
	} else {
		return 0
	}
}
func (d *DataStore) hookPlanetFile(name string) bool {
	if constants.FILE_PLANET == name {
		return d.customPlanet
	}
	return false
}
