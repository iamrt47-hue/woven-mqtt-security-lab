import os
import paho.mqtt.client as mqtt

BROKER = "localhost"
SENSOR_TOPIC = "woven/district1/crosswalk/sensor"
SHUTTLE_CMD_TOPIC = "woven/district1/shuttle01/command"

def on_connect(client, userdata, flags, reason_code, properties):
    print(f"🧠 [WOVEN BRAINS ONLINE / 制御システム起動完了] Status: {reason_code}")
    client.subscribe(SENSOR_TOPIC)

def on_message(client, userdata, msg):
    payload = msg.payload.decode()
    print(f"📡 [SENSOR ALERT / センサー受信] {msg.topic}: {payload}")
    
    if "PEDESTRIAN_DETECTED" in payload:
        command = "ACTION: YIELD_AND_STOP / 停止命令"
        print("🚨 [DECISION / 判断] Pedestrian in path! Sending command to shuttle...")
        client.publish(SHUTTLE_CMD_TOPIC, command)

client = mqtt.Client(mqtt.CallbackAPIVersion.VERSION2)
client.username_pw_set("brains_ctrl", os.getenv("MQTT_PASS", "CHANGE_ME"))
client.on_connect = on_connect
client.on_message = on_message
client.connect(BROKER, 1883, 60)
client.loop_forever()
