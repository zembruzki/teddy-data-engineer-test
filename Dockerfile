FROM apache/airflow:2.10.3-python3.11


USER root
RUN apt update && apt install -y vim pkg-config default-libmysqlclient-dev build-essential

USER airflow
ADD requirements.txt .

RUN pip install apache-airflow==${AIRFLOW_VERSION} -r requirements.txt