cdef class HeaderFormat:

    cdef bytes  start
    cdef set    tags
    cdef bint   printNaKeys
    cdef size_t headerBufferLength
    