#! /bin/bash
kv4cj_path=$(cd `dirname $0`; pwd)
#kv4cj_path=$(pwd)


# check libcore.so
if [ ! -d "${kv4cj_path}/lib/" ];then
    mkdir ${kv4cj_path}/lib
    echo "Please copy libcore.so to the folder ${kv4cj_path}/lib."
    exit 1
fi

if [ ! -f "${kv4cj_path}/lib/libcore.so" ];then
    echo "Please copy libcore.so to the folder ${kv4cj_path}/lib."
    exit 1
fi

# libmymmkv.so
cd ${kv4cj_path}/mmkv_cpp
if [ -f "Makefile" ];then
    make clean
fi

# "/usr1/ohos/llvm/bin/" 为 ohos 编译器路径，请自行修改
# "/usr1/ohos/llvm/include/aarch64-linux-ohos" 为 ohos 头文件路径，请自行修改
# "/usr1/ohos/usr/lib/aarch64-linux-ohos"、"/usr1/ohos/linux-x86_64/llvm/lib/clang/12.0.1/lib/aarch64-linux-ohos"、
# "/usr1/ohos/linux-x86_64/llvm/lib/aarch64-linux-ohos" 为 ohos 库路径，请自行修改
./configure --cxx="/usr1/ohos/linux-x86_64/llvm/bin/clang++" --cross-prefix="/usr1/ohos/linux-x86_64/llvm/bin/llvm-" \
--target=aarch64-linux-ohos \
--ldflags="-L/usr1/ohos/usr/lib/aarch64-linux-ohos -L/usr1/ohos/linux-x86_64/llvm/lib/clang/12.0.1/lib/aarch64-linux-ohos -L/usr1/ohos/linux-x86_64/llvm/lib/aarch64-linux-ohos --no-undefined" \
--cxxflags="-I/usr1/ohos/usr/include/aarch64-linux-ohos -D__DEFINED_max_align_t"
make

# kv4cj
cd  ${kv4cj_path}/
echo start build kv4cj
cjpm build -V
cp ${kv4cj_path}/lib/*.so ${kv4cj_path}/build/kv4cj/
echo end build kv4cj
