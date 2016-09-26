#cython: language_level=3

from .capi.obidms       cimport OBIDMS_p
from .capi.obidmscolumn cimport OBIDMS_column_p
from .capi.obiview      cimport Obiview_p
from .capi.obitypes     cimport obiversion_t, OBIType_t, index_t
from ._obitaxo          cimport OBI_Taxonomy


cdef class OBIDMS_column:

    cdef  str                column_alias               # associated property: alias
    cdef  str                original_name              # associated_property: original_name
    cdef  int                version                    # associated_property: version
    cdef  str                data_type                  # associated property: data_type
    cdef  index_t            nb_elements_per_line       # associated property: nb_elements_per_line
    cdef  list               elements_names             # associated property: elements_names
    cdef  index_t            lines_used                 # associated property: lines_used
    
    cdef  OBIDMS_column_p*   pointer
    cdef  OBIDMS             dms
    cdef  OBIView            view
    cdef  str                dms_name
        
    cpdef str     get_creation_date(self)
    cpdef str     get_comments(self)
    cpdef dict    get_references(self)
    
    cpdef         close(self)
    @staticmethod
    cdef  object  get_subclass_type(OBIDMS_column_p column_p)


cdef class OBIDMS_column_multi_elts(OBIDMS_column):
    
    cpdef set_line(self, index_t line_nb, dict values)


cdef class OBIDMS_column_line:

    cdef OBIDMS_column column
    cdef index_t index


cdef class OBIView:
    
    cdef Obiview_p pointer
    cdef str       name
    cdef str       comments
    cdef dict      columns
    cdef OBIDMS    dms
    
    cpdef delete_column(self, str column_name)
    cpdef add_column(self, 
                     str column_name, 
                     obiversion_t version_number=*, 
                     str alias=*,
                     str type=*,
                     index_t nb_lines=*, 
                     index_t nb_elements_per_line=*,
                     list elements_names=*,
                     str indexer_name=*,
                     str associated_column_name=*,
                     obiversion_t associated_column_version=*,
                     str comments=*,
                     bint create=*
                    )
    cpdef change_column_alias(self, str current_alias, str new_alias)
    cpdef update_column_pointers(self)
    cpdef save_and_close(self)
    cpdef str get_name(self)
    cpdef dict get_columns(self)
    cpdef int get_line_count(self)
    

cdef class OBIView_NUC_SEQS(OBIView):
    
    cpdef delete_column(self, str column_name)
    cpdef align(self,
                OBIView oview, 
                OBIView iview2=*, 
                double threshold=*, 
                bint normalize=*, 
                int reference=*, 
                bint similarity_mode=*
               )


cdef class OBIView_line :

    cdef index_t index
    cdef OBIView view


cdef class OBIDMS:

    cdef OBIDMS_p pointer
    cdef str dms_name
    
    cpdef close(self)
    cpdef OBI_Taxonomy open_taxonomy(self, str taxo_name)
    cpdef OBIView open_view(self, str view_name)
    cpdef OBIView new_view(self, str view_name, object view_to_clone=*, list line_selection=*, str view_type=*, str comments=*, bint quality_column=*)
    cpdef dict read_view_infos(self, str view_name)
#    cpdef dict read_views(self)    TODO

