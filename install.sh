#!/bin/bash

# Deepfake Face Swap Script
# Converted from Jupyter notebook

set -e  # Exit on any error

# Configuration - Update these paths as needed
FOLDER="./drive/MyDrive/"
WORKSPACE="$FOLDER/deepfake"
MATERIAL="$FOLDER/materials"

echo "Starting Deepfake Face Swap Process..."

# Set up workspace directory structure
echo "Setting up workspace directories..."
if [ -d "$WORKSPACE" ]; then
    echo "Workspace exists at $WORKSPACE, clearing all contents..."
    rm -rf "$WORKSPACE"
fi

# Create workspace and subfolders
mkdir -p "$WORKSPACE/src"
mkdir -p "$WORKSPACE/dst" 
mkdir -p "$WORKSPACE/models"
mkdir -p "$WORKSPACE/swapped"
echo "Workspace directories created"

# Clone and setup FaceSwap application
echo "Cloning FaceSwap repository..."
APP_DIR="./app"

if [ -d "$APP_DIR" ]; then
    echo "Destination $APP_DIR exists, removing it..."
    rm -rf "$APP_DIR"
fi

# Clone the FaceSwap repository
git clone https://github.com/deepfakes/faceswap.git "$APP_DIR"
echo "FaceSwap repository cloned to $APP_DIR"

# Set up Python virtual environment
echo "Setting up Python virtual environment..."
python -m pip install --user virtualenv
python -m virtualenv --python=/usr/bin/python3.10 ./app

# Update package lists and install dependencies
echo "Installing system dependencies..."
apt update

# Install CUDA dependencies (if needed)
echo "Installing CUDA dependencies..."
# Remove existing CUDA
apt --purge remove "*cublas*" "cuda*" "nsight*" "nvidia*" -y

# Add NVIDIA package repository
wget https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2004/x86_64/cuda-ubuntu2004.pin
mv cuda-ubuntu2004.pin /etc/apt/preferences.d/cuda-repository-pin-600
apt-key adv --fetch-keys https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2004/x86_64/3bf863cc.pub
add-apt-repository "deb https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2004/x86_64/ /"

# Install CUDA 11.8
apt update
apt -y install upgrade cuda-11-8 --allow-change-held-packages

# Update environment variables for current session
export PATH="/usr/local/cuda-11.8/bin:$PATH"
export LD_LIBRARY_PATH="/usr/local/cuda-11.8/lib64:$LD_LIBRARY_PATH"

# Verify CUDA installation
nvcc --version

# Install cuDNN
echo "Installing cuDNN..."
apt install libcudnn8=8.1.*-1+cuda11.2 libcudnn8-dev=8.1.*-1+cuda11.2 -y

# Install Python Tkinter
apt install python3-tk -y

# Change to app directory
cd "$APP_DIR"

# Install Python dependencies
echo "Installing Python dependencies..."
./bin/python -m pip install -r ./requirements/_requirements_base.txt
./bin/python -m pip install tensorflow==2.10.0 numpy==1.25.2
./bin/python -m pip install nvidia-ml-py

# Test TensorFlow GPU availability
echo "Testing TensorFlow GPU availability..."
./bin/python -c "import os; os.environ['LD_LIBRARY_PATH']='/usr/local/cuda-11.2/lib64:/usr/lib/x86_64-linux-gnu:' + os.environ.get('LD_LIBRARY_PATH',''); import tensorflow as tf; print(tf.config.list_physical_devices('GPU'))"

echo "=== EXTRACTION PHASE ==="

# Extract faces from source video
echo "Extracting faces from source video..."
./bin/python faceswap.py extract \
  -i "$MATERIAL/src.mp4" \
  -o "$WORKSPACE/src" \
  -D s3fd \
  -A fan

# Extract faces from destination video  
echo "Extracting faces from destination video..."
./bin/python faceswap.py extract \
  -i "$MATERIAL/dst.mp4" \
  -o "$WORKSPACE/dst" \
  -D s3fd \
  -A fan

echo "=== TRAINING PHASE ==="

# Train the face swap model
echo "Training face swap model..."
./bin/python faceswap.py train \
  -A "$WORKSPACE/src" \
  -B "$WORKSPACE/dst" \
  -m "$WORKSPACE/models" \
  -t realface \
  --batch-size 16 \
  -i 3000 \
  -s 500

echo "=== CONVERSION PHASE ==="

# Convert the destination video with face swap
echo "Converting video with face swap..."
./bin/python faceswap.py convert \
  -i "$MATERIAL/dst.mp4" \
  -o "$WORKSPACE/result" \
  -m "$WORKSPACE/models" \
  -w ffmpeg \
  --mask-type extended \
  --color-adjustment match-hist \
  -O 100 \
  -r "$MATERIAL/dst.mp4"

echo "=== PROCESS COMPLETED ==="
echo "Face swap process completed successfully!"
echo "Output video saved to: $WORKSPACE/result/dst_converted.mp4"