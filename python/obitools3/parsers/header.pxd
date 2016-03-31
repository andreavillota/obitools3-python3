#cython: language_level=3

cdef object __etag__(str x)

cpdef tuple parseHeader(str header)
