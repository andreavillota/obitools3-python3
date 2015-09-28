#cython: language_level=3


cdef extern from "obierrno.h" nogil:
    extern int obi_errno
