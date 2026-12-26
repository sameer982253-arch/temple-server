FROM ubuntu:22.04
RUN apt-get update && apt-get install -y wget unzip libfontconfig1
WORKDIR /app
RUN wget -q https://github.com \
    && unzip Godot_v4.3-stable_linux.x86_64.zip \
    && mv Godot_v4.3-stable_linux.x86_64 godot_server \
    && chmod +x godot_server \
    && rm Godot_v4.3-stable_linux.x86_64.zip
COPY Server.gd .
COPY project.godot .
CMD ["./godot_server", "--headless", "--script", "Server.gd"]
