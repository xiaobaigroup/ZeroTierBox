#ifndef ZEROTIERBOX_DATASTORE_H
#define ZEROTIERBOX_DATASTORE_H

#include "Interface.h"
#include <hilog/log.h>
#include <iostream>
#include <fstream>
#include <string>
#include <cstring>
#include <cstdio>
#include <sys/stat.h>  // For mkdir()
#include <unistd.h>    // For unlink()
#undef LOG_TAG
#define LOG_TAG  "DataStore"

const std::string FILE_PLANET = "planet";
const std::string FILE_CUSTOM_PLANET = "planet.custom";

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
        OH_LOG_INFO(LOG_APP, "Writing File: %{public}s, to: %{public}s", name.c_str(), fileDir.c_str());
        if (hookPlanetFile(name)) {
            return 0;
        }

        std::string fullPath = fileDir + "/" + name;
        
        // Create directories if needed
        size_t lastSlash = name.rfind('/');
        if (lastSlash != std::string::npos) {
            std::string dirPath = fileDir + "/" + name.substr(0, lastSlash);
            if (!createDirectories(dirPath)) {
                return -1;
            }
        }

        // Write file
        std::ofstream file(fullPath, std::ios::binary);
        if (!file) {
            OH_LOG_ERROR(LOG_APP, "Error creating file: %{public}s ,%{public}s", name.c_str(), fullPath.c_str());
            return -1;
        }
        
        file.write(static_cast<const char*>(buffer), bufferLength);
        if (!file) {
            OH_LOG_ERROR(LOG_APP, "Error writing to file: %{public}s", name.c_str());
            return -1;
        }
        OH_LOG_INFO(LOG_APP, "Writing to file finished");
        return 0;
    }

    int64_t OnDataStoreGet(const std::string& name, void* buffer, unsigned int bufferLength) override {
        std::string fileName = name;
        if (hookPlanetFile(fileName)) {
            fileName = FILE_CUSTOM_PLANET;
        }
        OH_LOG_INFO(LOG_APP, "OnDataStoreGet %{public}s", fileName.c_str());
        
        std::string fullPath = fileDir + "/" + fileName;

        // Check if file exists
        struct stat st;
        if (stat(fullPath.c_str(), &st) != 0) {
            return 0;
        }

        // Read file
        std::ifstream file(fullPath, std::ios::binary);
        if (!file) {
            OH_LOG_ERROR(LOG_APP, "Error opening file: %{public}s", fileName.c_str());
            return -1;
        }

        file.seekg(0, std::ios::end);
        size_t size = file.tellg();
        file.seekg(0, std::ios::beg);
        
        if (size > bufferLength) {
            OH_LOG_ERROR(LOG_APP, "Buffer too small for file: %{public}s", fileName.c_str());
            return -2;
        }

        file.read(static_cast<char*>(buffer), size);
        return static_cast<int64_t>(size);
    }

    int OnDelete(const std::string& name) override {
        OH_LOG_INFO(LOG_APP, "Deleting file: %{public}s", name.c_str());
        if (hookPlanetFile(name)) {
            return 0;
        }

        std::string fullPath = fileDir + "/" + name;
        if (unlink(fullPath.c_str()) == 0) {
            return 1;
        } else {
            OH_LOG_ERROR(LOG_APP, "Error deleting file: %{public}s", name.c_str());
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
                OH_LOG_ERROR(LOG_APP, "Error creating directory: %{public}s", dir.c_str());
                return false;
            }
        }

        // Create the final directory
        status = mkdir(path.c_str(), 0755);
        if (status != 0 && errno != EEXIST) {
            OH_LOG_ERROR(LOG_APP, "Error creating directory: %{public}s", path.c_str());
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