# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a **Dify plugin** that provides access to OpenAI-API-compatible models (LLMs, reranking, text embedding, speech-to-text, and text-to-speech). The plugin allows Dify users to connect to any service that follows the OpenAI API standard, such as LM Studio, llama.cpp, vLLM, SGLang, and other custom endpoints.

## Commands

```bash
# Install dependencies
uv sync

# Install dev dependencies (linting, testing)
uv sync --group dev

# Format code
uv run black . -C -l 100

# Lint and auto-fix
uv run ruff check --fix

# Run tests
pytest
```

## Architecture

### Directory Structure

```
langgenius-openai_api_compatible_0.0.35/
├── main.py                    # Plugin entry point (DifyPluginEnv)
├── manifest.yaml              # Plugin metadata (version, author, supported model types)
├── provider/
│   ├── openai_api_compatible.py    # Provider class (credentials validation)
│   └── openai_api_compatible.yaml  # Provider/model configuration schema
└── models/
    ├── common_openai.py      # Shared utilities for OpenAI API calls
    ├── llm/llm.py             # LLM implementation with thinking mode support
    ├── text_embedding/        # Text embedding models
    ├── rerank/                # Reranking models
    ├── speech2text/           # Speech-to-text models
    └── tts/                   # Text-to-speech models
```

### Key Components

1. **Provider** (`provider/openai_api_compatible.py`): Extends `ModelProvider`, validates credentials via `validate_provider_credentials`

2. **Model Classes**: Each model type extends the corresponding base class from `dify_plugin`:
   - `LLM` (`models/llm/llm.py`): Supports thinking mode, structured output, vision, function calling
   - `TextEmbeddingModel`, `RerankModel`, `Speech2TextModel`, `TTSModel`

3. **Common Utilities** (`models/common_openai.py`): Shared `_CommonOpenAI` class with:
   - `_to_credential_kwargs()`: Transforms credentials to API kwargs
   - `_invoke_error_mapping`: Maps OpenAI errors to Dify unified errors

### Model Configuration

Models are configured through `provider/openai_api_compatible.yaml` which defines:
- Credential form schemas (API key, endpoint URL, model settings)
- Per-model-type settings (context size, vision support, thinking mode, etc.)
- `extra.python` section maps model types to their Python implementations

## Development Notes

- **Python version**: 3.12
- **Entry point**: `main.py` uses `dify_plugin.Plugin(DifyPluginEnv())`
- **Compatibility**: The LLM model supports both strict OpenAI compatibility and extended mode for vLLM/SGLang backends
- **Thinking mode**: Configurable per-model via `agent_thought_support` credential (supports thinking-only, non-thinking-only, or both modes)
