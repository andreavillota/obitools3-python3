#cython: language_level=3


cdef extern from "obierrno.h":
    int obi_errno
