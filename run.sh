#!/bin/bash

# This script installs Telegraf and starts the sensor binary

OS=$(uname -s | tr '[:upper:]' '[:lower:]')
SUDO=sudo

if [[ $(command -v telegraf) == "" ]]; then
        if [ "$OS" == "darwin" ]; then
            if [[ $(command -v brew) == "" ]]; then
                echo "Unable to install Telegraf due to Homebrew missing in the system."
                echo "Please, install Homebrew before running the sensor."
            else 
                brew update && brew install telegraf
            fi        
        elif [ "$OS" == "linux" ]; then
            if command -v apt-get; then
                if $SUDO -n true 2>&1; then
                    # Verify the primary key fingerprint, not a file hash: InfluxData rotates signing subkeys, which changes the file.
                    if ! curl -fsSL https://repos.influxdata.com/influxdata-archive.key > influxdata-archive.key \
                        || ! gpg --show-keys --with-fingerprint --with-colons ./influxdata-archive.key 2>&1 | grep -q '^fpr:\+24C975CBA61A024EE1B631787C3D57159FC2F927:$'; then
                        echo "Failed to download or verify InfluxData signing key. Aborting Telegraf install."
                        exit 1
                    fi
                    $SUDO mkdir -p /etc/apt/keyrings
                    gpg --dearmor < influxdata-archive.key | $SUDO tee /etc/apt/keyrings/influxdata-archive.gpg > /dev/null
                    echo 'deb [signed-by=/etc/apt/keyrings/influxdata-archive.gpg] https://repos.influxdata.com/debian stable main' | $SUDO tee /etc/apt/sources.list.d/influxdata.list
                    $SUDO apt-get update && $SUDO apt-get install -y telegraf
                else    
                    echo "Telegraf sensor must run with sudo permission. Run viam-server with sudo."
                    exit 1
                fi
            else
                echo "Unable to install Telegraf due to apt-get missing in the system."
                echo "Please, install Telegraf on your device following your system specific instructions:"
                echo "https://docs.influxdata.com/telegraf/v1/install/"
            fi
        fi

else 
    echo "Telegraf available in the system. Skipping installation."
fi

if [[ $(command -v telegraf) == "" ]]; then
    echo "Telegraf is not installed. Not starting the sensor."
    exit 1
fi
exec ./bin "$@"