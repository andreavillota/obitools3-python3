#cython: language_level=3

from .capidmscolumn cimport *


cdef class OBIDMS_column:
    
    def __init__(self, dms_name, column_name, type, nb_elements, nb_elements_per_line=1, elements_names=None):
        if elements_names == None :  
            elements_names = "[\""+column_name.decode('utf-8')+"\"]"
            elements_names = bytes(elements_names, 'utf-8')
        self.dms = obi_dms(dms_name)
        self.pointer = obi_create_column(self.dms, column_name, type, nb_elements, nb_elements_per_line, elements_names)
