.PHONY: all test clean
all: lab-cpp lab-go

lab-cpp: cpp/main.cpp
	$(CXX) -std=c++17 -Wall -Wextra -pedantic $(CPPFLAGS) $< $(LDFLAGS) -lpq -o $@

lab-go: main.go go.mod go.sum $(wildcard sql/*.sql)
	go build -o $@ .

test: all
	go test -count=1 -v
	sh compare.sh

clean:
	rm -f lab-go lab-cpp
