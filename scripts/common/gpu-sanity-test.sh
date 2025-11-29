#!/bin/bash
# Common: GPU Sanity Test
# Quick benchmark to verify GPU is working correctly

set -e

echo "=== GPU Sanity Test ==="
echo ""

# Detect platform and GPU
OS=$(uname -s)
ARCH=$(uname -m)

echo "Platform: $OS ($ARCH)"
echo ""

# Check for PyTorch
if ! python3 -c "import torch" 2>/dev/null; then
    echo "❌ PyTorch not installed. Install with:"
    echo "   pip install torch"
    exit 1
fi

# Run GPU test
python3 << 'EOF'
import torch
import time
import sys

def test_gpu():
    print("=== PyTorch GPU Test ===\n")
    
    # Check available backends
    print("Available backends:")
    print(f"  CUDA: {torch.cuda.is_available()}")
    print(f"  MPS:  {torch.backends.mps.is_available() if hasattr(torch.backends, 'mps') else False}")
    print()
    
    # Determine device
    if torch.cuda.is_available():
        device = torch.device("cuda")
        device_name = torch.cuda.get_device_name(0)
        print(f"Using CUDA device: {device_name}")
    elif hasattr(torch.backends, 'mps') and torch.backends.mps.is_available():
        device = torch.device("mps")
        device_name = "Apple Silicon (MPS)"
        print(f"Using MPS device: {device_name}")
    else:
        device = torch.device("cpu")
        device_name = "CPU"
        print(f"Using CPU (no GPU acceleration)")
    
    print()
    
    # Matrix multiplication benchmark
    print("=== Matrix Multiplication Benchmark ===")
    sizes = [1000, 2000, 4000]
    
    for size in sizes:
        # Create random matrices
        a = torch.randn(size, size, device=device)
        b = torch.randn(size, size, device=device)
        
        # Warm up
        torch.matmul(a, b)
        if device.type == "cuda":
            torch.cuda.synchronize()
        
        # Benchmark
        start = time.perf_counter()
        iterations = 10
        for _ in range(iterations):
            c = torch.matmul(a, b)
        if device.type == "cuda":
            torch.cuda.synchronize()
        elif device.type == "mps":
            c.cpu()  # Force sync
        elapsed = time.perf_counter() - start
        
        avg_time = elapsed / iterations * 1000
        gflops = (2 * size**3) / (avg_time / 1000) / 1e9
        
        print(f"  {size}x{size}: {avg_time:.2f}ms avg, {gflops:.1f} GFLOPS")
    
    print()
    
    # Memory test
    if device.type == "cuda":
        print("=== GPU Memory ===")
        total = torch.cuda.get_device_properties(0).total_memory / 1e9
        allocated = torch.cuda.memory_allocated(0) / 1e9
        print(f"  Total: {total:.1f} GB")
        print(f"  Allocated: {allocated:.2f} GB")
        print()
    
    # Simple neural network test
    print("=== Neural Network Test ===")
    
    # Create a simple model
    model = torch.nn.Sequential(
        torch.nn.Linear(784, 256),
        torch.nn.ReLU(),
        torch.nn.Linear(256, 128),
        torch.nn.ReLU(),
        torch.nn.Linear(128, 10)
    ).to(device)
    
    # Create dummy data
    batch_size = 64
    x = torch.randn(batch_size, 784, device=device)
    
    # Forward pass
    start = time.perf_counter()
    for _ in range(100):
        y = model(x)
    if device.type == "cuda":
        torch.cuda.synchronize()
    elif device.type == "mps":
        y.cpu()
    elapsed = time.perf_counter() - start
    
    print(f"  100 forward passes: {elapsed*1000:.1f}ms")
    print(f"  Throughput: {100*batch_size/elapsed:.0f} samples/sec")
    print()
    
    print("✅ GPU sanity test passed!")
    return True

if __name__ == "__main__":
    try:
        test_gpu()
    except Exception as e:
        print(f"❌ Test failed: {e}")
        sys.exit(1)
EOF

echo ""
echo "=== Test Complete ==="
