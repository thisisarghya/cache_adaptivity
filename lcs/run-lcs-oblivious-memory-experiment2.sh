#!/bin/bash
set -ex
g++ -std=c++11 lcs-classic-bench.cpp -o lcs-classic-bench
g++ -std=c++11 lcs-hirschberg-bench.cpp -o lcs-hirschberg-bench
g++ -std=c++11 lcs-oblivious-bench.cpp -o lcs-oblivious-bench

# declare -a length=( 262144 524288 1048576 2097152 ) experiment2
declare -a length=( 524288 1048576 2097152 4194304 ) #experiment 2a
declare -a programs=( "lcs-classic-bench" "lcs-hirschberg-bench" "lcs-oblivious-bench" )
memory=4194304

for l in "${length[@]}" ; do
	for p in "${programs[@]}" ; do
		filename="data/data-"$l".in"
		bash -c "echo $memory > /sys/fs/cgroup/memory/cache-test-arghya/memory.limit_in_bytes"
		echo $filename $p $l $memory
		cgexec -g memory:cache-test-arghya ./$p $l 1 < $filename #dummy run
		echo "Running 1 concurrent process"
		cgexec -g memory:cache-test-arghya ./$p $l 1 < $filename
		cgexec -g memory:cache-test-arghya ./$p $l 1 < $filename
		wait
		memory=$(($memory*2))
		bash -c "echo $memory > /sys/fs/cgroup/memory/cache-test-arghya/memory.limit_in_bytes"
		echo "Running 2 concurrent processes"
		cgexec -g memory:cache-test-arghya ./$p $l 1 < $filename &
		cgexec -g memory:cache-test-arghya ./$p $l 1 < $filename
		wait
		cgexec -g memory:cache-test-arghya ./$p $l 1 < $filename &
		cgexec -g memory:cache-test-arghya ./$p $l 1 < $filename
		wait
		memory=$(($memory*2))
		bash -c "echo $memory > /sys/fs/cgroup/memory/cache-test-arghya/memory.limit_in_bytes"
		echo "Running 4 concurrent processes"
		cgexec -g memory:cache-test-arghya ./$p $l 1 < $filename &
		cgexec -g memory:cache-test-arghya ./$p $l 1 < $filename &
		cgexec -g memory:cache-test-arghya ./$p $l 1 < $filename &
		cgexec -g memory:cache-test-arghya ./$p $l 1 < $filename
		wait
		memory=$(($memory/2))
	done
done