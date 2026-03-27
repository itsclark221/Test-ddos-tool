#!/bin/bash

echo "🚀 Installing SNCK Web Panel..."

# -------- Install Dependencies --------
apt update -y >/dev/null 2>&1
apt install -y python3 python3-pip >/dev/null 2>&1
pip3 install flask >/dev/null 2>&1

# -------- Create Backend --------
cat > server.py << 'EOF'
from flask import Flask, request, jsonify
import socket, threading, time

app = Flask(__name__)
logs = []

def udp_test(ip, port):
    sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    data = b"SNCK_PACKET"

    for i in range(300):
        try:
            sock.sendto(data, (ip, port))
            logs.append(f"[SNCK] Packet {i} sent to {ip}:{port}")
        except:
            logs.append("[SNCK] Error")
        time.sleep(0.03)

@app.route("/start", methods=["POST"])
def start():
    ip = request.json.get("ip")
    port = int(request.json.get("port"))

    threading.Thread(target=udp_test, args=(ip, port)).start()
    return jsonify({"status": "started"})

@app.route("/logs")
def get_logs():
    return jsonify(logs[-100:])

app.run(host="0.0.0.0", port=3000)
EOF

# -------- Create Frontend --------
cat > index.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
<title>SNCK PANEL</title>
<style>
body {
    background:black;
    color:#00ffcc;
    font-family:monospace;
    text-align:center;
}
input {
    padding:10px;
    margin:5px;
    background:#111;
    color:#0f0;
    border:1px solid #0f0;
}
button {
    padding:10px 20px;
    background:#0f0;
    border:none;
    cursor:pointer;
}
#console {
    margin-top:20px;
    height:250px;
    overflow:auto;
    border:1px solid #0f0;
}
</style>
</head>
<body>

<h1>🚀 SNCK PANEL</h1>

<input id="ip" placeholder="UDP IP"><br>
<input id="port" placeholder="PORT"><br>
<button onclick="start()">START</button>

<div id="console"></div>

<script>
async function start(){
    let ip=document.getElementById("ip").value;
    let port=document.getElementById("port").value;

    await fetch('/start',{
        method:'POST',
        headers:{'Content-Type':'application/json'},
        body:JSON.stringify({ip,port})
    });
}

async function logs(){
    let res=await fetch('/logs');
    let data=await res.json();
    document.getElementById("console").innerHTML=data.join("<br>");
}

setInterval(logs,1000);
</script>

</body>
</html>
EOF

# -------- Serve Frontend --------
echo "🌐 Starting SNCK server..."

python3 server.py &

sleep 2

# Simple HTTP server for frontend
python3 -m http.server 8080 >/dev/null 2>&1 &

echo ""
echo "=================================="
echo " SNCK PANEL RUNNING 🚀"
echo "=================================="
echo "Open in browser:"
echo "👉 http://localhost:8080"
echo ""
echo "If using VPS/Codespaces:"
echo "👉 Open PORT 8080"
echo ""
