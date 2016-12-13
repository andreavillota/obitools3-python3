#cython: language_level=3

from ._obidms cimport OBIView
from ._obiseq cimport OBI_Nuc_Seq, OBI_Nuc_Seq_Stored


cdef class OBIView_NUC_SEQS(OBIView):
    pass