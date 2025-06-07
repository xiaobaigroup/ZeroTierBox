#ifndef ZEROTIERBOX_DATASTORE_H
#define ZEROTIERBOX_DATASTORE_H

#include "Interface.h"
#include <iostream>
#include <fstream>
#include <string>
#include <cstring>
#include <cstdio>
#include <sys/stat.h>  // For mkdir()
#include <dirent.h>    // For directory operations
#include <unistd.h>    // For unlink()

const std::string DataStoreTAG = "DataStore";
const std::string FILE_PLANET = "planet";
const std::string FILE_CUSTOM_PLANET = "customPlanet";

class DataStore : public DataStoreGetListener, public DataStorePutListener {
public:
    std::string fileDir;
    bool customPlanet;

    DataStore(const std::string& dir, bool custom = false)
        : fileDir(dir), customPlanet(custom) {
        // Ensure directory ends with separator
        if (!fileDir.empty() && fileDir.back() != '/') {
            fileDir += '/';
        }
    }

    int OnDataStorePut(const std::string& name, const void* buffer, int bufferLength, bool secure) override {
        std::cout << DataStoreTAG << " Writing File: " << name << ", to: " << fileDir << std::endl;
        if (hookPlanetFile(name)) {
            return 0;
        }

        std::string fullPath = fileDir + name;
        
        // Create directories if needed
        size_t lastSlash = name.rfind('/');
        if (lastSlash != std::string::npos) {
            std::string dirPath = fileDir + name.substr(0, lastSlash);
            if (!createDirectories(dirPath)) {
                return -1;
            }
        }

        // Write file
        std::ofstream file(fullPath, std::ios::binary);
        if (!file) {
            std::cerr << "Error creating file: " << name << std::endl;
            return -1;
        }
        
        file.write(static_cast<const char*>(buffer), bufferLength);
        if (!file) {
            std::cerr << "Error writing to file: " << name << std::endl;
            return -1;
        }

        std::cout << "Writing to file finished" << std::endl;
        return 0;
    }

    int64_t OnDataStoreGet(const std::string& name, void* buffer, unsigned int bufferLength) override {
        std::string fileName = name;
        if (hookPlanetFile(fileName)) {
            fileName = FILE_CUSTOM_PLANET;
        }

        std::cout << DataStoreTAG << " OnDataStoreGet: " << fileName << std::endl;
        std::string fullPath = fileDir + fileName;

        // Check if file exists
        struct stat st;
        if (stat(fullPath.c_str(), &st) != 0) {
            return 0;
        }

        // Read file
        std::ifstream file(fullPath, std::ios::binary);
        if (!file) {
            std::cerr << "Error opening file: " << fileName << std::endl;
            return -1;
        }

        file.seekg(0, std::ios::end);
        size_t size = file.tellg();
        file.seekg(0, std::ios::beg);
        
        if (size > bufferLength) {
            std::cerr << "Buffer too small for file: " << fileName << std::endl;
            return -2;
        }

        file.read(static_cast<char*>(buffer), size);
        return static_cast<int64_t>(size);
    }

    int OnDelete(const std::string& name) override {
        std::cout << DataStoreTAG << " Deleting File: " << name << std::endl;
        if (hookPlanetFile(name)) {
            return 0;
        }

        std::string fullPath = fileDir + name;
        if (unlink(fullPath.c_str()) == 0) {
            return 1;
        } else {
            std::cerr << "Error deleting file: " << name << std::endl;
            return 0;
        }
    }

private:
    bool hookPlanetFile(const std::string& name) {
        return (FILE_PLANET == name) && customPlanet;
    }

    bool createDirectories(const std::string& path) {
        size_t pos = 0;
        std::string dir;
        int status = 0;

        while ((pos = path.find_first_of('/', pos + 1)) != std::string::npos) {
            dir = path.substr(0, pos);
            status = mkdir(dir.c_str(), 0755);
            if (status != 0 && errno != EEXIST) {
                std::cerr << "Error creating directory: " << dir << std::endl;
                return false;
            }
        }

        // Create the final directory
        status = mkdir(path.c_str(), 0755);
        if (status != 0 && errno != EEXIST) {
            std::cerr << "Error creating directory: " << path << std::endl;
            return false;
        }

        return true;
    }

    bool directoryExists(const std::string& path) {
        struct stat st;
        return (stat(path.c_str(), &st) == 0) && S_ISDIR(st.st_mode);
    }
};

#endif // ZEROTIERBOX_DATASTORE_H