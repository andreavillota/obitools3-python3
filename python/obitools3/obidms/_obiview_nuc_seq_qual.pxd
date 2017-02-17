#cython: language_level=3

from .capi.obitypes cimport index_t

from ._obidms cimport OBIDMS
from ._obiview cimport OBIView
from ._obiview_nuc_seq cimport OBIView_NUC_SEQS, OBIView_NUC_SEQS_line_selection


cdef class OBIView_NUC_SEQS_QUAL(OBIView_NUC_SEQS):
    cpdef OBIView clone(self, 
                        str view_name, 
                        str comments=*)
    
    @staticmethod
    cdef OBIView new(OBIDMS dms, 
                     str view_name, 
                     str comments=*)

    @staticmethod
    cdef OBIView open(OBIDMS dms, 
                      str view_name)


cdef class OBIView_NUC_SEQS_QUAL_line_selection(OBIView_NUC_SEQS_line_selection):
    cpdef OBIView materialize(self,
                              str view_name,
                              str comments=*)
