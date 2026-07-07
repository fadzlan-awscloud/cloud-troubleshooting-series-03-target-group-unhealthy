#!/bin/bash

apt update -y

apt install -y python3 python3-pip

pip3 install flask

cat <<EOF > /home/ubuntu/app.py
from flask import Flask

app = Flask(__name__)

@app.route("/")
def home():
    return "<h1>CTS-03 Production Application Running</h1>"

app.run(host="0.0.0.0", port=5000)
EOF

nohup python3 /home/ubuntu/app.py > /home/ubuntu/app.log 2>&1 &