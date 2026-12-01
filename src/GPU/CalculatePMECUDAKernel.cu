#ifdef GOMC_CUDA

#include <cub/block/block_reduce.cuh>
#include <cub/device/device_reduce.cuh>
#include <cuda.h>
#include <cuda_runtime.h>

#include <vector>
#include <cmath>
#include <iostream>

#include "BoxDimensions.h"
#include "CUDAMemoryManager.cuh"
#include "CalculatePMECUDAKernel.cuh"
#include "CalculateMinImageCUDAKernel.cuh"
#include "ConstantDefinitionsCUDAKernel.cuh"
#include "MoveSettings.h"

#ifndef M_PI
#define M_PI 3.14159265358979323846
#endif

void CallUpdateVectorsAndRecipTermsGPU(VariablesCUDA *vars)
{

#ifndef NDEBUG
  checkLastErrorCUDA(__FILE__, __LINE__);
#endif

    int threadsPerBlock = 32;
    int blocksPerGrid = 4;
    UpdateVectorsAndRecipTermsKernel<<<blocksPerGrid, threadsPerBlock>>>();

#ifndef NDEBUG
  checkLastErrorCUDA(__FILE__, __LINE__);
#endif
}

void CallUpdateGreenFunctionGPU(VariablesCUDA *vars, int Kx, int Ky, int Kz, int halfKz, 
                                double Lx, double Ly, double Lz, double* gf_out, double vol, 
                                double pre, std::vector<double> bx, std::vector<double> by,
                                std::vector<double>bz)
{
//cudaMemcpy required for bx, by, bz, and gf_out
//Check for correct {&, *} in passing pointer var gf_out
//'SIZE' is a placeholder
  std::cout << "HELP!!! HELP ME!!!!" << std::endl;
  int N_complex = Kx * Ky * halfKz;

    cudaMemcpy(vars->gpu_x, bx.data(), bx.size() * sizeof(double), 
               cudaMemcpyHostToDevice);
    cudaMemcpy(vars->gpu_y, by.data(), by.size() * sizeof(double),
               cudaMemcpyHostToDevice);
    cudaMemcpy(vars->gpu_z, bz.data(), bz.size() * sizeof(double),
               cudaMemcpyHostToDevice);
//I think gf_out only contains one item
    CUMALLOC((void**)&vars->gpu_gf_out, N_complex * sizeof(double));

#ifndef NDEBUG
  checkLastErrorCUDA(__FILE__, __LINE__);
#endif

    dim3 threadsPerBlock(8,8,4);
    dim3 blocksPerGrid(
      (Kx  + threadsPerBlock.x - 1) / threadsPerBlock.x,
      (Ky + threadsPerBlock.y - 1) / threadsPerBlock.y,
      (Kz  + threadsPerBlock.z - 1) / threadsPerBlock.z);

    UpdateGreenFunctionKernel<<<blocksPerGrid, threadsPerBlock>>>(
      vars->gpu_x, vars->gpu_y, vars->gpu_z, vars->gpu_gf_out,
      Kx, Ky, Kz, halfKz, Lx, Ly, Lz, vol, pre);

#ifndef NDEBUG
  checkLastErrorCUDA(__FILE__, __LINE__);
#endif

    cudaMemcpy(gf_out, vars->gpu_gf_out, N_complex * sizeof(double),
               cudaMemcpyDeviceToHost);

    CUFREE(vars->gpu_gf_out);
    
#ifndef NDEBUG
  checkLastErrorCUDA(__FILE__, __LINE__);
#endif
}

void CallSumMeshEnergyGPU(VariablesCUDA *vars)
{
#ifndef NDEBUG
  checkLastErrorCUDA(__FILE__, __LINE__);
#endif

    int threadsPerBlock = 32;
    int blocksPerGrid = 4;
    SumMeshEnergyKernel<<<blocksPerGrid, threadsPerBlock>>>();

#ifndef NDEBUG
  checkLastErrorCUDA(__FILE__, __LINE__);
#endif
}

__global__ void UpdateVectorsAndRecipTermsKernel()
{

}

__global__ void UpdateGreenFunctionKernel(const double *__restrict__ gpu_x, const double *__restrict__ gpu_y,
    const double *__restrict__ gpu_z, double *__restrict__ gpu_gf_out,
    int Kx, int Ky, int Kz, int halfKz, double Lx, double Ly, double Lz,
    double vol, double pre)
{
  //This might be correct..?
  int x = blockIdx.x * blockDim.x + threadIdx.x;
  int y = blockIdx.y * blockDim.y + threadIdx.y;
  int z = blockIdx.z * blockDim.z + threadIdx.z;

  if (x >= Kx || y >= Ky || z >= halfKz) {return;}

  int kx_int = (x <= Kx / 2) ? x : x - Kx;
  double kx = 2.0 * M_PI * kx_int / Lx;

  int ky_int = (y <= Ky / 2) ? y : y - Ky;
  double ky = 2.0 * M_PI * ky_int / Ly;

  double kz = 2.0 * M_PI * z / Lz;
  double kSq = kx * kx + ky * ky + kz * kz;
  int idx = (x * Ky + y) * halfKz + z;

  if (kSq == 0) {gpu_gf_out[idx] = 0.0;}
  else{
    gpu_gf_out[idx] = num::qqFact * (4.0 * M_PI / (vol * kSq)) *
                  exp(-pre * kSq) * gpu_x[x] * gpu_y[y] * gpu_z[z];
  }
}

__global__ void SumMeshEnergyKernel()
{

}


#endif
