FROM python:3.9-slim

# Create a non-root user
RUN useradd -m appuser

# Set working directory
WORKDIR /app

# Install dependencies first for caching
COPY src/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY src/ .

# Change ownership to non-root user
USER appuser

# Expose internal port
EXPOSE 5000

# Run the application
CMD ["python", "app.py"]
