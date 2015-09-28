#cython: language_level=3

cdef bytes str2bytes(str string):
    return string.encode('ascii')

cdef str bytes2str(bytes string):
    return string.decode('ascii')