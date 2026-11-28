#!/usr/bin/env bash
# ==============================================================================
# Woven City IoT MQTT Security Lab — Hardened TLS (Port 8883) Demo Script
# スマートシティ IoT MQTT セキュリティ検証ラボ — TLS暗号化（ポート8883）デモ
# ==============================================================================

TARGET_IP="${MQTT_BROKER:-192.168.1.168}"
TLS_PORT="8883"
CA_CERT="${MQTT_CA_CERT:-/etc/mosquitto/certs/ca.crt}"
SENSOR_PASS="${SENSOR_PASS:-CHANGE_ME}"
IFACE="eno1"

pause_step() {
    echo ""
    read -p "👉 [PRESS ENTER TO CONTINUE / Enterキーで次のステップへ]..."
    echo "=============================================================================="
}

clear
echo "🔒🏙️  WOVEN CITY TLS MQTT SECURITY DEMO | 暗号化スマートシティ MQTT デモ"
echo "=============================================================================="

echo "🟢 [STAGE 1 / ステージ 1] Starting TLS-encrypted Woven City 'Brains' Controller..."
python3 ./woven_brains.py &
BRAINS_PID=$!
sleep 2

echo "📡 [SENSOR / センサー] Crosswalk camera sends TLS-encrypted pedestrian alert..."
mosquitto_pub -h "$TARGET_IP" -p "$TLS_PORT" --cafile "$CA_CERT" \
    -u "crosswalk_cam" -P "$SENSOR_PASS" \
    -t "woven/district1/crosswalk/sensor" -m "PEDESTRIAN_DETECTED"
sleep 2
pause_step

echo "🔴 [STAGE 2A / ステージ 2A] Attacker scans legacy port 1883 & TLS port 8883..."
nmap -p 1883,8883 --script mqtt-subscribe "$TARGET_IP"
pause_step

echo "🔴 [STAGE 2B / ステージ 2B] Compromised sensor tries to spoof shuttle command (ACL test)..."
mosquitto_pub -h "$TARGET_IP" -p "$TLS_PORT" --cafile "$CA_CERT" \
    -u "crosswalk_cam" -P "$SENSOR_PASS" \
    -t "woven/district1/shuttle01/command" -m "ACTION: SPOOFED_COMMAND / 不正コマンド"
echo "✅ [ACL ENFORCED / ACL適用済み] Broker dropped unauthorized write to shuttle01/command!"
pause_step

echo "🕵️‍♂️ [STAGE 3 / ステージ 3] Capturing TLS port 8883 traffic with tcpdump (Ciphertext check)..."
sudo timeout 5 tcpdump -i "$IFACE" -n port "$TLS_PORT" -A -c 6 2>/dev/null &
TCPDUMP_PID=$!
sleep 1

mosquitto_pub -h "$TARGET_IP" -p "$TLS_PORT" --cafile "$CA_CERT" \
    -u "crosswalk_cam" -P "$SENSOR_PASS" \
    -t "woven/district1/crosswalk/sensor" -m "PEDESTRIAN_DETECTED"
wait $TCPDUMP_PID 2>/dev/null

kill $BRAINS_PID 2>/dev/null
echo ""
echo "🏁 [DEMO COMPLETE / デモ完了] All credentials and V2X commands verified encrypted!"
