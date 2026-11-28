# 🏙️ Woven City IoT MQTT Security Lab | スマートシティ MQTT セキュリティ検証ラボ

## 📌 Overview | 概要
A hands-on IoT penetration testing and DevSecOps hardening simulation modeling smart-city vehicle-to-infrastructure (V2X) telemetry using **Eclipse Mosquitto** and **Python (`paho-mqtt`)** on **Rocky Linux 10**.

## 🏗️ Architecture | システム構成
- **MQTT Broker:** Eclipse Mosquitto 2.0.22 (`Rocky Linux 10`)
- **Central Controller ("Brains"):** `woven_brains.py` (`brains_ctrl`) — listens to crosswalk sensors and dispatches automated stop commands to autonomous shuttles.
- **Edge Sensor:** Crosswalk pedestrian detector (`crosswalk_cam`)
- **Actuator:** Autonomous shuttle (`shuttle01`)

## ⚔️ Offensive Pentesting Scenarios (CompTIA PenTest+) | 攻撃検証シナリオ
1. **Anonymous Topic Enumeration:** Discovering exposed `$SYS/#` broker telemetry via `nmap -p 1883 --script mqtt-subscribe`.
2. **Unauthorized Command Injection:** Spoofing shuttle control commands over unauthenticated topics.
3. **Cleartext Credential Sniffing:** Capturing plaintext `CONNECT` credentials (`crosswalk_cam`) on port `1883` using `tcpdump`.

## 🛡️ Defensive Hardening | セキュリティ強化対策
- **Authentication:** Disabled anonymous connections (`allow_anonymous false`) and enforced `mosquitto_passwd` credentials.
- **Least-Privilege ACLs:** Restricted `crosswalk_cam` to write-only sensor topics and `shuttle01` to read-only command topics.
- **Transport Encryption:** Migrated broker traffic from plaintext port `1883` to encrypted **TLS on port `8883`**.
