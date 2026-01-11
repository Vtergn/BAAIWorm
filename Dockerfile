# 1. 基础镜像：Ubuntu 20.04 + CUDA 11.4
FROM nvidia/cuda:11.4.3-devel-ubuntu20.04

# 设置环境变量
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Asia/Shanghai

# 2. 安装系统依赖
RUN apt-get update && apt-get install -y \
    git cmake libpython3-dev python3-pip libeigen3-dev \
    libgl-dev libxrandr-dev libxinerama-dev libxcursor-dev \
    libxi-dev freeglut3-dev libglew-dev wget build-essential \
    pkg-config \
    && rm -rf /var/lib/apt/lists/*

# 3. 安装 Boost 1.79 (源码编译)
WORKDIR /tmp
COPY boost_1_79_0.tar.gz /tmp/

# 注意：这里增加了 link=shared 和 runtime-link=shared 显式声明（虽然通常是默认值），确保生成 .so 动态库
RUN tar -xzf boost_1_79_0.tar.gz \
    && cd boost_1_79_0 \
    && ./bootstrap.sh --with-python=python3 \
    && ./b2 --with-python --with-filesystem --with-system --prefix="/usr/local" link=shared runtime-link=shared install \
    && cd .. && rm -rf boost_1_79_0*

# 4. 安装 OptiX 7.0.0
COPY NVIDIA-OptiX-SDK-7.0.0-linux64.sh /tmp/
# --prefix=/usr/local 会将文件安装到 /usr/local/NVIDIA-OptiX-SDK-7.0.0-linux64
RUN chmod +x /tmp/NVIDIA-OptiX-SDK-7.0.0-linux64.sh \
    && /tmp/NVIDIA-OptiX-SDK-7.0.0-linux64.sh --skip-license --prefix=/usr/local \
    && rm /tmp/NVIDIA-OptiX-SDK-7.0.0-linux64.sh

# [关键补充] 设置 OptiX 环境变量，确保 CMake 能找到它
ENV OptiX_INSTALL_DIR=/usr/local/NVIDIA-OptiX-SDK-7.0.0-linux64

# [关键补充] 将 /usr/local/lib 加入动态库搜索路径，确保运行时能找到 Boost
ENV LD_LIBRARY_PATH=/usr/local/lib:$LD_LIBRARY_PATH

# 5. Python 依赖
RUN pip3 install --upgrade pip
COPY requirements.txt /tmp/
# 去掉了 "|| echo..."，建议让报错暴露出来，否则缺少依赖后续会更麻烦
RUN pip3 install -r /tmp/requirements.txt

# 6. 设置工作目录
WORKDIR /app