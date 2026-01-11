cmake_minimum_required(VERSION 3.10)
project(interact)

# 1. 编译选项
add_compile_options(-fPIC -std=gnu++11)

# 2. 包含路径
include_directories(
    /usr/include/python3.8
    /usr/local/include
    /usr/include/eigen3
    /workspace/neuronXcore
    /workspace/neuronXcore/rtn
    /workspace/neuronXcore/ext
    /workspace/Metaworm/sim
    /workspace/Metaworm/render
    /workspace/owl/owl/include
    /workspace/owl/samples/common
    /workspace/owl/samples/common/owlViewer
)

# 3. 源码定义 (包含基类源码以解决 RTTI 报错)
set(interact_sources
    "interact.cpp"
    "/workspace/owl/samples/common/owlViewer/OWLViewer.cpp"
    "/workspace/owl/samples/common/owlViewer/Camera.cpp"
    "/workspace/owl/samples/common/owlViewer/FlyMode.cpp"
    "/workspace/owl/samples/common/owlViewer/InspectMode.cpp"
)

# 4. 二进制零件 (剔除含有 main 的 neuronXcore.cpp.o)
set(obj_dir "/workspace/build/neuronXcore/rtn/CMakeFiles/neuronXcore.dir")
set(stitched_objs
    "${obj_dir}/viewer.cpp.o"
    "${obj_dir}/OptixTubes.cpp.o"
    "${obj_dir}/TubesUtils.cpp.o"
    "${obj_dir}/BasicNeurons.cpp.o"
    "${obj_dir}/CameraTrack.cpp.o"
    "${obj_dir}/CameraMode.cpp.o"
    "${obj_dir}/Curve.cpp.o"
    "${obj_dir}/profiler.cpp.o"
    "${obj_dir}/material.cpp.o"
    "${obj_dir}/Triangles.cpp.o"
    "${obj_dir}/CmdlineParser.cpp.o"
    "${obj_dir}/cuda_compile_ptx_1_generated_common.cu.ptx_embedded.c.o"
    "${obj_dir}/cuda_compile_ptx_2_generated_basicNeurons.cu.ptx_embedded.c.o"
)

# 5. 生成动态库
add_library(interact SHARED ${interact_sources} ${stitched_objs})

# 6. 链接底层库 (重点 GLEW)
target_link_libraries(interact PRIVATE 
    render
    sim 
    fem 
    owl_static 
    imgui 
    GLEW        # <--- 补上这一行，解决 __glew 报错
    /usr/local/lib/libboost_filesystem.so 
    /usr/local/lib/libboost_python38.so 
    /usr/lib/x86_64-linux-gnu/libtbb.so.2 
    /usr/local/cuda/lib64/libcudart.so 
    GL X11 pthread dl m
)

set_target_properties(interact PROPERTIES PREFIX "")
