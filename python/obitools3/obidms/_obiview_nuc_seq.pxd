#cython: language_level=3

from ._obidms cimport OBIDMS
from ._obiview cimport OBIView, OBIView_line_selection


cdef class OBIView_NUC_SEQS(OBIView):

    cpdef OBIView clone(self, 
                        str new_view_name, 
                        str comments=*)
    
    cpdef OBIView_line_selection new_selection(self, list lines=*)

    @staticmethod
    cdef OBIView new(OBIDMS dms, 
                     str view_name, 
                     str comments=*)

    @staticmethod
    cdef OBIView open(OBIDMS dms, 
                      str view_name)


cdef class OBIView_NUC_SEQS_line_selection(OBIView_line_selection):

    cpdef OBIView materialize(self,
                              str view_name,
                              str comments=*)
