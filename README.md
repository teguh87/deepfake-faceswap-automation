# Deepfake Face Swap Automation Script

An automated shell script for performing face swaps using the FaceSwap framework with GPU acceleration.

## Overview

This project provides a complete automation script that performs face swapping between two videos using deep learning models. The script handles everything from environment setup to final video generation.

## Features

- 🚀 **Automated Setup**: Complete environment and dependency installation
- 🎯 **GPU Acceleration**: CUDA 11.8 and cuDNN support for faster processing  
- 🎭 **Advanced Face Detection**: Uses S3FD detector and FAN alignment
- 🧠 **RealFace Model**: High-quality face swap using RealFace architecture
- 📹 **Video Processing**: Direct video-to-video face swapping
- 🎨 **Post-processing**: Color matching and mask blending for realistic results

## Prerequisites

- Ubuntu 20.04 or compatible Linux distribution
- NVIDIA GPU with compute capability 7.0+ (Tesla T4 or better)
- Python 3.10
- Root/sudo access for system package installation
- At least 10GB free disk space

## Installation

1. **Clone this repository**
```bash
git clone https://github.com/teguhh87/deepfake-faceswap-automation.git
cd deepfake-faceswap-automation
```

2. **Configure paths**
Edit the script to set your specific paths:
```bash
# Update these paths in deepfake_faceswap_script.sh
FOLDER=/path/to/your
WORKSPACE="$FOLDER/workspace"
MATERIAL="$FOLDER/materials"
```

3. **Make the script executable**
```bash
chmod +x deepfake_faceswap_script.sh
```

**Note**: The script will automatically clone the [FaceSwap repository](https://github.com/deepfakes/faceswap) during execution, so you don't need to manually install it.

## Usage

### Quick Start

1. **Prepare your videos**
   - Place source video as `src.mp4` in your materials folder
   - Place destination video as `dst.mp4` in your materials folder

2. **Run the script**
```bash
sudo ./deepfake_faceswap_script.sh
```

3. **Monitor progress**
The script will display progress through three main phases:
   - **Extraction**: Face detection and extraction from videos
   - **Training**: Model training (3000 iterations by default)
   - **Conversion**: Face swap application and video generation

### Directory Structure

```
workspace/
├── src/           # Extracted source faces
├── dst/           # Extracted destination faces  
├── models/        # Trained model files
├── swapped/       # Intermediate files
└── result/        # Final output video
```

## Configuration Options

### Training Parameters

You can modify training parameters in the script:

```bash
./bin/python faceswap.py train \
  -A "$WORKSPACE/src" \
  -B "$WORKSPACE/dst" \
  -m "$WORKSPACE/models" \
  -t realface \
  --batch-size 16 \    # Adjust based on GPU memory
  -i 3000 \            # Number of iterations
  -s 500               # Save interval
```

### Conversion Settings

Customize the conversion process:

```bash
./bin/python faceswap.py convert \
  -i "$MATERIAL/dst.mp4" \
  -o "$WORKSPACE/result" \
  -m "$WORKSPACE/models" \
  -w ffmpeg \
  --mask-type extended \        # Mask type: extended, components, etc.
  --color-adjustment match-hist \ # Color matching method
  -O 100 \                     # Output quality (0-100)
  -r "$MATERIAL/dst.mp4"
```

## Technical Details

### Models Used
- **Detector**: S3FD (S3 Face Detector) for robust face detection
- **Aligner**: FAN (Face Alignment Network) for precise landmark detection
- **Trainer**: RealFace architecture for high-quality face generation

### GPU Requirements
- **CUDA**: 11.8
- **cuDNN**: 8.1.x
- **TensorFlow**: 2.10.0 with GPU support
- **Minimum VRAM**: 4GB recommended, 8GB+ for optimal performance

## Troubleshooting

### Common Issues

**CUDA Installation Problems**
```bash
# Verify CUDA installation
nvcc --version

# Check GPU availability in TensorFlow
python -c "import tensorflow as tf; print(tf.config.list_physical_devices('GPU'))"
```

**Memory Issues**
- Reduce batch size in training parameters
- Use smaller input videos
- Monitor GPU memory usage with `nvidia-smi`

**Poor Results**
- Ensure source and destination faces are well-lit and clearly visible
- Use videos with consistent face angles
- Increase training iterations for better quality
- Check that faces are properly detected in extraction phase

### Performance Optimization

- **Batch Size**: Increase for faster training (if GPU memory allows)
- **Image Quality**: Higher resolution inputs produce better results
- **Training Duration**: More iterations generally improve quality
- **Face Quantity**: More diverse training faces improve generalization

## Output

The final face-swapped video will be saved as:
```
{WORKSPACE}/result/dst_converted.mp4
```

## Legal and Ethical Considerations

⚠️ **Important**: This tool is for educational and research purposes only.

- Only use on content you own or have explicit permission to modify
- Respect privacy and consent of individuals in videos
- Be aware of local laws regarding synthetic media
- Consider adding watermarks or disclaimers to generated content
- Do not use for creating misleading or harmful content

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/improvement`)
3. Commit your changes (`git commit -am 'Add new feature'`)
4. Push to the branch (`git push origin feature/improvement`)
5. Create a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- [FaceSwap](https://github.com/deepfakes/faceswap) - Core face swapping framework
- [S3FD](https://github.com/sfzhang15/S3FD) - Face detection model
- [Face Alignment Network](https://github.com/1adrianb/face-alignment) - Facial landmark detection

## Support

If you encounter issues or have questions:

1. Check the [troubleshooting section](#troubleshooting)
2. Review [FaceSwap documentation](https://faceswap.dev/)
3. Open an issue on GitHub with detailed error information

---

**Disclaimer**: This software is provided as-is for educational purposes. Users are responsible for ensuring ethical and legal use of the technology.