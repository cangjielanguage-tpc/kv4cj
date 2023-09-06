#! /bin/bash
cryptocj_path=$(cd `dirname $0`; pwd)
#cryptocj_path=$(pwd)


# check libcryto.so
if [ ! -d "${cryptocj_path}/lib/" ];then
    mkdir ${cryptocj_path}/lib
    echo "Please copy libcryto.so to the folder ${cryptocj_path}/lib."
    exit 1
fi

if [ ! -f "${cryptocj_path}/lib/libcrypto.so" ];then
    echo "Please copy libcryto.so to the folder ${cryptocj_path}/lib."
    exit 1
fi

# libmycrypto.so
cd ${cryptocj_path}/openssl_c/src
if [ -f "Makefile" ];then
    make clean
fi

# "/usr1/ohos/llvm/bin/"为ohos编译路径，
# "/usr1/ohos/llvm/include/aarch64-linux-ohos"为ohos头文件路径，请自行修改
./configure --cc="/usr1/ohos/llvm/bin/clang" --cross-prefix="/usr1/ohos/llvm/bin/llvm-" \
--target=aarch64-linux-ohos --cflags="-I/usr1/ohos/llvm/include/aarch64-linux-ohos"
make

# cryptocj
cd  ${cryptocj_path}/
echo start build cryptocj
cjpm build -V
cp ${cryptocj_path}/lib/*.so ${cryptocj_path}/build/cryptocj/
echo end build cryptocj
