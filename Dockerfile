FROM python:3.9-slim
WORKDIR /tmp
COPY StreamlitApplication/approval.py .
RUN pip install --no-cache-dir streamlit boto3
EXPOSE 8501
CMD ["streamlit", "run", "approval.py", "--server.port=8501", "--server.headless=true", "--server.address=0.0.0.0"]