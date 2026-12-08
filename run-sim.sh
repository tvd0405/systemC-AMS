#!/bin/bash
export SYSTEMC_HOME=/home/lroot/sysC-AMS/systemc-home
export SYSTEMC_AMS_HOME=/home/lroot/sysC-AMS/AMS-home
export VERILATOR_ROOT=`verilator -getenv VERILATOR_ROOT`

# Step 1: Verilate RTL into SystemC C++ wrapper
verilator --sc -Wall digital_dsp.sv

# Step 2: Compile Verilator-generated C++ library
make -C obj_dir -f Vdigital_dsp.mk \
  CPPFLAGS="-std=c++17 -I$SYSTEMC_HOME/include -I$VERILATOR_ROOT/include"

g++ -std=c++17 main.cpp \
  -Iobj_dir \
  -I$VERILATOR_ROOT/include \
  -I$SYSTEMC_HOME/include \
  -I$SYSTEMC_AMS_HOME/include \
  obj_dir/Vdigital_dsp__ALL.a \
  $VERILATOR_ROOT/include/verilated.cpp \
  $VERILATOR_ROOT/include/verilated_threads.cpp \
  -L$SYSTEMC_HOME/lib -L$SYSTEMC_AMS_HOME/lib \
  -Wl,-rpath,$SYSTEMC_HOME/lib -Wl,-rpath,$SYSTEMC_AMS_HOME/lib \
  -lsystemc-ams -lsystemc -lpthread -lm \
  -o sim_mixed

export LD_LIBRARY_PATH=$SYSTEMC_HOME/lib:$LD_LIBRARY_PATH
./sim_mixed
