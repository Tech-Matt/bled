// Code that clang makes for Microsoft's C runtime mentions this symbol whenever it uses floats. MinGW
// doesn't have it, and all that matters is that it's there.
int _fltused = 0x9875;
