#include <iostream>
#include <vector>
#include <cmath>
#include <fstream>
#include <string>
#include <omp.h>
#define mat_width 4000
#define pad_int 30.0

void buf_a__load_from_file(std::ifstream & infile, std::vector<double> & buf_a) {
	int max_it = mat_width * mat_width;
	std::string wordbuf;
	for (int it = 0; it < max_it;) {
		char c = infile.get();
		double num;
		switch (c) {
			case '\n':
			case ',':
				num = std::stof(wordbuf);
				buf_a[it] = num;
				it++;
				// std::cout << std::to_string(num) << std::endl;
				wordbuf = "";
				continue;
			default: wordbuf += c; continue;
		}
	}
}

void buf_a__save_to_file(std::ofstream & outfile, std::vector<double> & buf_b) {
	for (int i = 0; i < mat_width; i++) {
		outfile << std::to_string(buf_b[i * mat_width]);
		for (int j = 1; j < mat_width; j++) {
			outfile << "," << std::to_string(buf_b[i * mat_width + j]);
		}
		outfile << std::endl;
	}
}

double set(int i, int j, double val, std::vector<double> & from) {
	bool is_i_out = i < 0 || i >= mat_width;
	bool is_j_out = j < 0 || j >= mat_width;
	if (is_i_out || is_j_out) {
		return val * pad_int;
	} else {
		return val * from[i * mat_width + j];
	}
}

// DISCUSSION: omp is runtime specializer

double kern[9] = {
	0.05, 0.1, 0.05,
	0.1,  0.4, 0.1,
	0.05, 0.1, 0.05
};

double fold(
		std::vector<double> & buf_a,
		std::vector<double> & buf_b
) {
	double base = omp_get_wtime();
	for (int i = -1; i <= mat_width - 2; i++) {
		for (int j = -1; j <= mat_width - 2; j++) {
			// double a, b, c;
			// double d, e, f;
			// double g, h, i_;
			// a = set(i, j, 0.05, buf_a);
			// b = set(i, j+1, 0.1,  buf_a);
			// c = set(i, j+2, 0.05, buf_a);
			// d = set(i+1, j, 0.1,  buf_a);
			// e = set(i+1, j+1, 0.4,  buf_a);
			// f = set(i+1, j+2, 0.1,  buf_a);
			// g = set(i+2, j, 0.05, buf_a);
			// h = set(i+2, j+1, 0.1,  buf_a);
			// i_ = set(i+2, j+2, 0.05, buf_a);
			// buf_b[(i+1)*mat_width + j + 1] = a + b + c + d + e + f + g + h + i_;
			double sum = 0.0;
			for (int k = 0; k < 9; k++) {
				sum += set(i + k / 3, j + k % 3, kern[k], buf_a);
			}
			buf_b[(i+1)*mat_width + j + 1] = sum;
		}
	}
	return omp_get_wtime() - base;
}

// based on the output-based convolution algorithm, we realized that each kernel computation has no data dependency with each other.
// [fold_2] is a parallization of [fold] where each matrix cell is assigned individually by kernel computations in parallel.
double fold_2(
		std::vector<double> & buf_a,
		std::vector<double> & buf_b
) {
	double base = omp_get_wtime();
#pragma omp parallel for schedule(static, 4000) collapse(2)
	for (int i = -1; i <= mat_width - 2; i++) {
		for (int j = -1; j <= mat_width - 2; j++) {
			double sum = 0.0;
			for (int k = 0; k < 9; k++) {
				sum += set(i + k / 3, j + k % 3, kern[k], buf_a);
			}
			buf_b[(i+1)*mat_width + j + 1] = sum;
		}
	}
	return omp_get_wtime() - base;
}

// we observe that the kernel size is constant not just within an iteration but within this whole program and its specification.
// [fold_3] is a specialization of [fold_2] where the iteration inside kernel computation is specialized to the N degree i.e. loop unrolling.
double fold_3(
		std::vector<double> & buf_a,
		std::vector<double> & buf_b
) {
	double base = omp_get_wtime();
#pragma omp parallel for schedule(static, 4000) collapse(2)
	for (int i = -1; i <= mat_width - 2; i++) {
		for (int j = -1; j <= mat_width - 2; j++) {
			double sum = 0.0;
#pragma omp unroll full
			for (int k = 0; k < 9; k++) {
				sum += set(i + k / 3, j + k % 3, kern[k], buf_a);
			}
			buf_b[(i+1)*mat_width + j + 1] = sum;
		}
	}
	return omp_get_wtime() - base;
}

void vec_copy(
		std::vector<double> & buf_a,
		std::vector<double> & buf_b
) {
	int max_it = mat_width * mat_width;
// FIXME(kinten) this is slower!?
// #pragma omp parallel for schedule(static, 16000000)
	for (int i = 0; i < max_it; i++) {
		buf_a[i] = buf_b[i];
	}
}

// NOTE(kinten): we used to adopt lazy loading of data. However, not only was the algorithm complex, but the piecemeal nature would obstruct static scheduling on whole matix.
// Memory: 256.3MB

//                    ./run    -> 0.403264, 0.422944
// OMP_NUM_THREADS=4  ./run_p  -> 0.172728, 0.177563
// OMP_NUM_THREADS=1  ./run_p1 -> 0.296780, 0.283958
// OMP_NUM_THREADS=4  ./run_p1 -> 0.137074, 0.136749
// OMP_NUM_THREADS=16 ./run_p1 -> 0.149971, 0.147686

// Does saving results to files matter? Apparently, marshal-then-write the matrix negatively impacts parallelism, compared to writing to ofstream eagerly.

int main() {
	std::vector<double> buf_a(mat_width*mat_width, std::nan(""));
	std::vector<double> buf_b(mat_width*mat_width, std::nan(""));
	std::ifstream infile("heat_matrix.csv");
	buf_a__load_from_file(infile, buf_a);
	for (int i = 0; i < 10; i++) {
		double time = fold_3(buf_a, buf_b);
		std::cout << std::to_string(time) << std::endl;
		std::string name;
		name += "out_heat_matrix_";
		name += std::to_string(i);
		name += ".csv";
		std::ofstream outfile(name);
		buf_a__save_to_file(outfile, buf_b);
		vec_copy(buf_a, buf_b);
	}
}
