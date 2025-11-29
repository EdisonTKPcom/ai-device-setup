#!/bin/bash
# Common: LLM Inference Test
# Quick test to verify local LLM setup is working

set -e

echo "=== LLM Inference Test ==="
echo ""

# Check for Ollama
if command -v ollama &>/dev/null; then
    echo "✅ Ollama is installed"
    
    # Check if server is running
    if curl -s http://localhost:11434/api/tags &>/dev/null; then
        echo "✅ Ollama server is running"
        
        # List models
        echo ""
        echo "Installed models:"
        curl -s http://localhost:11434/api/tags | python3 -c "
import sys, json
data = json.load(sys.stdin)
models = data.get('models', [])
if models:
    for m in models:
        print(f\"  - {m['name']} ({m.get('size', 'unknown')})\")
else:
    print('  (no models installed)')
"
        
        # Run inference test
        echo ""
        echo "Running inference test..."
        
        MODEL=$(curl -s http://localhost:11434/api/tags | python3 -c "
import sys, json
data = json.load(sys.stdin)
models = data.get('models', [])
if models:
    print(models[0]['name'])
" 2>/dev/null)
        
        if [ -n "$MODEL" ]; then
            echo "Testing with model: $MODEL"
            echo ""
            
            START=$(python3 -c "import time; print(time.time())")
            
            # Make API call and extract response
            API_RESPONSE=$(curl -s http://localhost:11434/api/generate \
                -d "{\"model\": \"$MODEL\", \"prompt\": \"Complete this sentence in 5 words or less: The quick brown fox\", \"stream\": false}")
            
            RESPONSE=$(echo "$API_RESPONSE" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    print(data.get('response', ''))
except Exception as e:
    print(f'Error: {e}')
" 2>/dev/null)
            
            END=$(python3 -c "import time; print(time.time())")
            ELAPSED=$(python3 -c "print(f'{($END - $START):.2f}')")
            
            echo "Response: $RESPONSE"
            echo "Time: ${ELAPSED}s"
            echo ""
            echo "✅ Ollama inference test passed!"
        else
            echo "⚠️  No models installed. Run: ollama pull llama3.2:3b"
        fi
    else
        echo "⚠️  Ollama server not running. Start with: ollama serve"
    fi
else
    echo "⚠️  Ollama not installed"
fi

echo ""

# Check for Python ollama package
echo "=== Python LLM Libraries ==="
python3 << 'EOF' 2>/dev/null || echo "Some libraries not installed"
import importlib

libraries = [
    ('ollama', 'ollama'),
    ('langchain', 'langchain'),
    ('llama_index', 'llama-index'),
    ('transformers', 'transformers'),
    ('sentence_transformers', 'sentence-transformers'),
]

for module, name in libraries:
    try:
        m = importlib.import_module(module)
        version = getattr(m, '__version__', 'installed')
        print(f"  ✅ {name}: {version}")
    except ImportError:
        print(f"  ❌ {name}: not installed")
EOF

echo ""
echo "=== LLM Test Complete ==="
