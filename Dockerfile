FROM ubuntu:22.04
RUN apt-get update && apt-get install -y wget unzip libfontconfig1
WORKDIR /app
RUN wget -O godot.zip https://github.com/godotengine/godot/releases/download/4.3-stable/Godot_v4.3-stable_linux.x86_64.zip && unzip godot.zip && mv Godot_v4.3-stable_linux.x86_64 godot_server && chmod +x godot_server && rm godot.zip
COPY Server.gd .
COPY project.godot .
CMD ["./godot_server", "--headless", "--script", "Server.gd"]

