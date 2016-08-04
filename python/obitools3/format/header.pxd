cdef class HeaderFormat:

    cdef str    start
    cdef set    tags
    cdef bint   printNaKeys
    cdef size_t headerBufferLength
    