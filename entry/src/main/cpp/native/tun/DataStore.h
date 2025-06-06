//
// Created on 2025/6/5.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".

#ifndef ZEROTIERBOX_DATASTORE_H
#define ZEROTIERBOX_DATASTORE_H
#include <iostream>
#include <fstream>
#include <filesystem>
#include <string>
#include <cstring>
#include <cstdio>

namespace fs = std::filesystem;

const std::string DataStoreTAG = "DataStore";
const std::string FILE_PLANET = "planet"; // Example constant for planet file name.
const std::string FILE_CUSTOM_PLANET = "customPlanet"; // Example custom planet file name.

class DataStore {
public:
    std::string fileDir;
    bool customPlanet;

    DataStore(const std::string& dir, bool custom = false)
        : fileDir(dir), customPlanet(custom) {}

    int OnDataStorePut(const std::string& name, const std::vector<char>& buffer, bool secure) {
        std::cout << DataStoreTAG << " Writing File: " << name << ", to: " << fileDir << std::endl;
        if (hookPlanetFile(name)) {
            return 0;
        }
        
        fs::path path = fileDir + name;
        if (name.find("/") != std::string::npos) {
            std::string dir = name.substr(0, name.rfind("/"));
            fs::path dirPath = fileDir + dir;
            if (!fs::exists(dirPath)) {
                try {
                    fs::create_directories(dirPath);
                } catch (const std::exception& e) {
                    std::cerr << "Error creating directory: " << e.what() << std::endl;
                    return -1;
                }
            }
        }

        try {
            std::ofstream file(path, std::ios::binary);
            if (!file) {
                std::cerr << "Error creating file: " << name << std::endl;
                return -1;
            }
            file.write(buffer.data(), buffer.size());
            std::cout << "Writing to file finished" << std::endl;
        } catch (const std::exception& e) {
            std::cerr << "Error writing to file: " << e.what() << std::endl;
            return -1;
        }
        return 0;
    }

    int64_t OnDataStoreGet(const std::string& name, std::vector<char>& buffer) {
        std::string fileName = name;
        if (hookPlanetFile(fileName)) {
            fileName = FILE_CUSTOM_PLANET;
        }

        std::cout << DataStoreTAG << " OnDataStoreGet: " << fileName << std::endl;
        fs::path path = fileDir + fileName;
        
        if (name.find("/") != std::string::npos) {
            if (!fs::exists(path)) {
                return 0;
            }
        }

        try {
            std::ifstream file(path, std::ios::binary);
            if (!file) {
                std::cerr << "Error opening file: " << fileName << std::endl;
                return -1;
            }

            file.seekg(0, std::ios::end);
            size_t size = file.tellg();
            file.seekg(0, std::ios::beg);

            buffer.resize(size);
            file.read(buffer.data(), size);

            return static_cast<int64_t>(size);
        } catch (const std::exception& e) {
            std::cerr << "Error reading file: " << e.what() << std::endl;
            return -2;
        }
    }

    int OnDelete(const std::string& name) {
        std::cout << DataStoreTAG << " Deleting File: " << name << std::endl;
        if (hookPlanetFile(name)) {
            return 0;
        }

        bool deleted = false;
        fs::path path = fileDir + name;
        
        if (name.find("/") != std::string::npos) {
            if (!fs::exists(path)) {
                deleted = true;
            } else {
                try {
                    fs::remove(path);
                    deleted = true;
                } catch (const std::exception& e) {
                    std::cerr << "Error deleting file: " << e.what() << std::endl;
                }
            }
        }

        return deleted ? 1 : 0;
    }

private:
    bool hookPlanetFile(const std::string& name) {
        if (FILE_PLANET == name) {
            return customPlanet;
        }
        return false;
    }
};

//int main() {
//    DataStore dataStore("./data", false);
//
//    // Example usage
//    std::vector<char> buffer = {'H', 'e', 'l', 'l', 'o'};
//    int result = dataStore.OnDataStorePut("example.txt", buffer, false);
//
//    if (result == 0) {
//        std::cout << "File written successfully!" << std::endl;
//    }
//
//    std::vector<char> readBuffer;
//    int64_t readResult = dataStore.OnDataStoreGet("example.txt", readBuffer);
//
//    if (readResult > 0) {
//        std::cout << "Read " << readResult << " bytes from the file." << std::endl;
//    }
//
//    result = dataStore.OnDelete("example.txt");
//    if (result == 1) {
//        std::cout << "File deleted successfully!" << std::endl;
//    }
//
//    return 0;
//}
#endif //ZEROTIERBOX_DATASTORE_H
