# Makefile for mymmkv

CC=gcc
CXX=g++

CFLAGS= -fPIC -Wall -Wextra -Wfloat-equal -std=c11 -std=gnu11 -fstack-protector-strong -O2
CXXFLAGS= -fPIC -Wall -Wextra -Wfloat-equal -fstack-protector-strong -std=c++1z -std=gnu++1z -O2

SFLAGS=-O
LDFLAGS= -L../lib -lcore -Wl,-z,relro,-z,now,-z,noexecstack
LDSHARED=gcc -shared
CPPLDSHARED=g++ -shared
STRIP=strip

SHAREDLIB=../lib/libmymmkv.so
LDIR=../lib

SHELL=/bin/sh

SRCDIR=
INC=-Iinclude

SRCS=$(wildcard $(SRCDIR)*.cpp)
OBJS=$(notdir $(patsubst %.cpp, %.o, $(SRCS)))

%.o: $(SRCDIR)%.cpp
	$(CXX) $(CXXFLAGS) $(INC) -c -o $@ $<

$(SHAREDLIB): $(OBJS)
	$(shell mkdir -p $(dir $(SHAREDLIB)))
	$(CPPLDSHARED) $(CXXFLAGS) -o $@ $(OBJS) $(LDFLAGS)
	$(STRIP) -s $(SHAREDLIB)

all: ../lib/libmymmkv.so

clean:
	rm -f *.o $(SHAREDLIB)

distclean: clean
	rm -f Makefile configure.log
	@if [ -f Makefile.in ]; then \
	printf 'all:\n\t-@echo "Please use ./configure first.  Thank you."\n' > Makefile ; \
	printf '\ndistclean:\n\tmake -f Makefile.in distclean\n' >> Makefile ; \
	touch -r $(SRCDIR)Makefile.in Makefile ; fi
