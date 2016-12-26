#cython: language_level=3

from ._obidms cimport OBIView
from ._obiseq cimport OBI_Nuc_Seq, OBI_Nuc_Seq_Stored


cdef class OBIView_NUC_SEQS_QUAL(OBIView_NUC_SEQS):
    cpdef OBIView clone(self, 
                        str view_name, 
                        OBIView_line_selection line_selection=*, 
                        str comments=*)
    
    @staticmethod
    cpdef OBIView new(OBIDMS dms, 
                      str view_name, 
                      str comments=*)

    @staticmethod
    cpdef OBIView open(OBIDMS dms, 
                       str view_name)

cdef class OBIView_NUC_SEQS_QUAL_line_selection(OBIView_NUC_SEQS_line_selection):
    cpdef OBIView materialize(self,
                              str view_name,
                              str comments=*)
