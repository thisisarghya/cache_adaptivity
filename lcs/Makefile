C_OPT = -std=c++11 

KERNELS = lcs-classic-bench lcs-classic lcs-hirschberg-bench lcs-hirschberg lcs-oblivious lcs-our-alg-opt-uneq
SUITE = $(KERNELS)

.PHONY: lcs
lcs: $(SUITE)

% : %.c
	$(CXX) $(C_OPT) $< -o $@
% : %.cpp
	$(CXX) $(C_OPT) $< -o $@
clean:
	rm -f $(SUITE)
