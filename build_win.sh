#! /bin/bash
lib_path=$(cd `dirname $0`; pwd)


# check libcore.dll
if [ ! -d "${lib_path}/lib/" ];then
    mkdir ${lib_path}/lib
    echo "Please copy libcore.dll to the folder ${lib_path}/lib."
    exit 1
fi

if [ ! -f "${lib_path}/lib/libcore.dll" ];then
    echo "Please copy libcore.dll to the folder ${lib_path}/lib."
    exit 1
fi

# libmymmkv.dll
cd ${lib_path}/mmkv_cpp
if [ -f "Makefile" ];then
    make clean
fi

./configure
make

# mmkv4cj
cd  ${lib_path}/
echo start build mmkv4cj
cjpm build -V
cp ${lib_path}/lib/*.dll ${lib_path}/build/mmkv4cj/
echo end build mmkv4cj
