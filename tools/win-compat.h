// A small difference between Microsoft's headers and the ones of MinGW-w64, for tools/win-cc.
//
// These two calls give back a struct, and on Windows the caller passes the place for it. Microsoft's
// macros want that place as an argument, while MinGW's hide it. We need the first kind here.
#pragma once
#include <windows.h>
#include <d3d12.h>
#undef ID3D12DescriptorHeap_GetCPUDescriptorHandleForHeapStart
#undef ID3D12DescriptorHeap_GetGPUDescriptorHandleForHeapStart
#define ID3D12DescriptorHeap_GetCPUDescriptorHandleForHeapStart(heap, out) ((heap)->lpVtbl->GetCPUDescriptorHandleForHeapStart((heap), (out)))
#define ID3D12DescriptorHeap_GetGPUDescriptorHandleForHeapStart(heap, out) ((heap)->lpVtbl->GetGPUDescriptorHandleForHeapStart((heap), (out)))
