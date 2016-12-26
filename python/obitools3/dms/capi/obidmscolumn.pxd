#cython: language_level=3

from ..capi.obidms   cimport OBIDMS_p
from ..capi.obitypes cimport const_char_p, \
                             OBIType_t, \
                             obiversion_t, \
                             obiint_t, \
                             obibool_t, \
                             obichar_t, \
                             obifloat_t, \
                             index_t, \
                             time_t

from libc.stdint cimport uint8_t


cdef extern from "obidmscolumn.h" nogil:
    
    struct Column_reference_t :
        const_char_p  column_name
        obiversion_t  version
    
    ctypedef Column_reference_t* Column_reference_p

    struct OBIDMS_column_header_t:
        size_t              header_size
        size_t              data_size
        index_t             line_count
        index_t             lines_used
        index_t             nb_elements_per_line
        const_char_p        elements_names
        OBIType_t           returned_data_type
        OBIType_t           stored_data_type
        time_t              creation_date
        obiversion_t        version
        obiversion_t        cloned_from
        const_char_p        name
        const_char_p        indexer_name
        Column_reference_t  associated_column
        const_char_p        comments
    
    ctypedef OBIDMS_column_header_t* OBIDMS_column_header_p

    struct OBIDMS_column_t:
        OBIDMS_p               dms
        OBIDMS_column_header_p header
        bint                   writable
        
    ctypedef OBIDMS_column_t* OBIDMS_column_p

    OBIDMS_column_p obi_create_column(OBIDMS_p dms, 
                                      const_char_p column_name, 
                                      OBIType_t type, 
                                      index_t nb_lines, 
                                      index_t nb_elements_per_line, 
                                      const_char_p elements_names,
                                      const_char_p indexer_name,
                                      const_char_p associated_colum_name,
                                      obiversion_t associated_colum_version,
                                      const_char_p comments)
                
    OBIDMS_column_p obi_open_column(OBIDMS_p dms, 
                                    const_char_p column_name, 
                                    obiversion_t version_number)
                
    OBIDMS_column_p obi_clone_column(OBIDMS_p dms, 
                                     OBIDMS_column_p line_selection,
                                     const_char_p column_name, 
                                     obiversion_t version_number, 
                                     bint clone_data)
    
    int obi_close_column(OBIDMS_column_p column)
    
    obiversion_t obi_column_get_latest_version_from_name(OBIDMS_p dms, 
                                                         const_char_p column_name)
        
    OBIDMS_column_header_p obi_column_get_header_from_name(OBIDMS_p dms, 
                                                           const_char_p column_name,
                                                           obiversion_t version_number)
    
    int obi_close_header(OBIDMS_column_header_p header)

    int obi_select(OBIDMS_column_p line_selection_column, index_t line_to_grep)
    
    int obi_column_prepare_to_get_value(OBIDMS_column_p column, index_t line_nb)


cdef extern from "obidmscolumn_int.h" nogil:

    int obi_column_set_obiint_with_elt_name(OBIDMS_column_p column, 
                                            index_t line_nb, 
                                            const_char_p element_name, 
                                            obiint_t value)

    int obi_column_set_obiint_with_elt_idx(OBIDMS_column_p column, 
                                           index_t line_nb, 
                                           index_t element_idx, 
                                           obiint_t value)
    
    obiint_t obi_column_get_obiint_with_elt_name(OBIDMS_column_p column, 
                                                 index_t line_nb, 
                                                 const_char_p element_name)
    
    obiint_t obi_column_get_obiint_with_elt_idx(OBIDMS_column_p column, 
                                                index_t line_nb, 
                                                index_t element_idx)

cdef extern from "obidmscolumn_bool.h" nogil:

    int obi_column_set_obibool_with_elt_name(OBIDMS_column_p column, 
                                             index_t line_nb, 
                                             const_char_p element_name, 
                                             obibool_t value)

    int obi_column_set_obibool_with_elt_idx(OBIDMS_column_p column, 
                                            index_t line_nb, 
                                            index_t element_idx, 
                                            obibool_t value)
    
    obibool_t obi_column_get_obibool_with_elt_name(OBIDMS_column_p column, 
                                                   index_t line_nb, 
                                                   const_char_p element_name)
    
    obibool_t obi_column_get_obibool_with_elt_idx(OBIDMS_column_p column, 
                                                  index_t line_nb, 
                                                  index_t element_idx)

cdef extern from "obidmscolumn_char.h" nogil:

    int obi_column_set_obichar_with_elt_name(OBIDMS_column_p column, 
                                             index_t line_nb, 
                                             const_char_p element_name, 
                                             obichar_t value)

    int obi_column_set_obichar_with_elt_idx(OBIDMS_column_p column, 
                                            index_t line_nb, 
                                            index_t element_idx, 
                                            obichar_t value)
    
    obichar_t obi_column_get_obichar_with_elt_name(OBIDMS_column_p column, 
                                                   index_t line_nb, 
                                                   const_char_p element_name)
    
    obichar_t obi_column_get_obichar_with_elt_idx(OBIDMS_column_p column, 
                                                  index_t line_nb, 
                                                  index_t element_idx)

cdef extern from "obidmscolumn_float.h" nogil:

    int obi_column_set_obifloat_with_elt_name(OBIDMS_column_p column, 
                                              index_t line_nb, 
                                              const_char_p element_name, 
                                              obifloat_t value)

    int obi_column_set_obifloat_with_elt_idx(OBIDMS_column_p column, 
                                             index_t line_nb, 
                                             index_t element_idx, 
                                             obifloat_t value)
    
    obifloat_t obi_column_get_obifloat_with_elt_name(OBIDMS_column_p column, 
                                                     index_t line_nb, 
                                                     const_char_p element_name)
    
    obifloat_t obi_column_get_obifloat_with_elt_idx(OBIDMS_column_p column, 
                                                    index_t line_nb, 
                                                    index_t element_idx)

cdef extern from "obidmscolumn_str.h" nogil:

    int obi_column_set_obistr_with_elt_name(OBIDMS_column_p column, 
                                            index_t line_nb, 
                                            const_char_p element_name, 
                                            const_char_p value)

    int obi_column_set_obistr_with_elt_idx(OBIDMS_column_p column, 
                                           index_t line_nb, 
                                           index_t element_idx, 
                                           const_char_p value)
    
    const_char_p obi_column_get_obistr_with_elt_name(OBIDMS_column_p column, 
                                                     index_t line_nb, 
                                                     const_char_p element_name)
    
    const_char_p obi_column_get_obistr_with_elt_idx(OBIDMS_column_p column, 
                                                    index_t line_nb, 
                                                    index_t element_idx)

cdef extern from "obidmscolumn_seq.h" nogil:

    int obi_column_set_obiseq_with_elt_name(OBIDMS_column_p column, 
                                            index_t line_nb, 
                                            const_char_p element_name, 
                                            const_char_p value)

    int obi_column_set_obiseq_with_elt_idx(OBIDMS_column_p column, 
                                           index_t line_nb, 
                                           index_t element_idx, 
                                           const_char_p value)
    
    char* obi_column_get_obiseq_with_elt_name(OBIDMS_column_p column, 
                                              index_t line_nb, 
                                              const_char_p element_name)
    
    char* obi_column_get_obiseq_with_elt_idx(OBIDMS_column_p column, 
                                             index_t line_nb, 
                                             index_t element_idx)


cdef extern from "obidmscolumn_qual.h" nogil:

    int obi_column_set_obiqual_char_with_elt_name(OBIDMS_column_p column, 
                                                  index_t line_nb, 
                                                  const_char_p element_name, 
                                                  const_char_p value)

    int obi_column_set_obiqual_char_with_elt_idx(OBIDMS_column_p column, 
                                                 index_t line_nb, 
                                                 index_t element_idx, 
                                                 const_char_p value)
    
    int obi_column_set_obiqual_int_with_elt_name(OBIDMS_column_p column, 
                                                  index_t line_nb, 
                                                  const_char_p element_name, 
                                                  const uint8_t* value,
                                                  int value_length)
    
    int obi_column_set_obiqual_int_with_elt_idx(OBIDMS_column_p column, 
                                                index_t line_nb, 
                                                index_t element_idx, 
                                                const uint8_t* value,
                                                int value_length)
    
    char* obi_column_get_obiqual_char_with_elt_name(OBIDMS_column_p column, 
                                                    index_t line_nb, 
                                                    const_char_p element_name)
    
    char* obi_column_get_obiqual_char_with_elt_idx(OBIDMS_column_p column, 
                                                   index_t line_nb, 
                                                   index_t element_idx)

    const uint8_t* obi_column_get_obiqual_int_with_elt_name(OBIDMS_column_p column, 
                                                            index_t line_nb, 
                                                            const_char_p element_name,
                                                            int* value_length)
    
    const uint8_t* obi_column_get_obiqual_int_with_elt_idx(OBIDMS_column_p column, 
                                                   index_t line_nb, 
                                                   index_t element_idx,
                                                   int* value_length)

