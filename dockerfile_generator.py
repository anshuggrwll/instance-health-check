#!/usr/bin/env python3  
"""
Dockerfile Generator using Ollama LLM

This script uses the Ollama AI model (llama3.2) to generate Dockerfiles
for applications based on the programming language specified by the user.

Usage:
    1. Ensure Ollama is running locally (ollama serve)
    2. Activate the virtual environment: source venv/bin/activate
    3. Run: python dockerfile_generator.py
    4. Enter the programming language when prompted (e.g., python, node, go, java)

Requirements:
    - Ollama installed and running locally
    - llama3.2 model pulled (ollama pull llama3.2)
    - Python ollama package (pip install ollama)
"""

import ollama

PROMPT = """
Generate a Dockerfile for a {language} application.
Include Base Image, Ports, Environment Variables, dependencies , setting the working directory 
adding source code and running the application.
"""

def generate_dockerfile(language: str) -> str:
    prompt = PROMPT.format(language=language)
    response = ollama.chat(model="llama3.2", messages=[{"role": "user", "content": prompt}])
    return response["message"]["content"]


if __name__ == "__main__":
    language = input("Enter the language: ")
    dockerfile = generate_dockerfile(language)
    print(dockerfile)
