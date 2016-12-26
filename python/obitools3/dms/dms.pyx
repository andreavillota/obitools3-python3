#cython: language_level=3

from libc.stdlib cimport malloc

from .capi.obidms cimport obi_dms, \
                          obi_close_dms
                          
from .capi.obidmscolumn cimport obi_close_column, \
                                OBIDMS_column_p, \
                                OBIDMS_column_header_p

from .capi.obiutils cimport obi_format_date

from .capi.obiview cimport Obiview_p, \
                           Obiview_infos_p, \
                           Alias_column_pair_p, \
                           obi_view_map_file, \
                           obi_view_unmap_file
                                              
from .capi.obitypes cimport const_char_p, \
                            OBIType_t, \
                            OBI_INT, \
                            OBI_FLOAT, \
                            OBI_BOOL, \
                            OBI_CHAR, \
                            OBI_QUAL, \
                            OBI_STR, \
                            OBI_SEQ, \
                            name_data_type, \
                            only_ATGC    # discuss
          
from obitools3.utils cimport bytes2str, \
                             str2bytes, \
                             tobytes
          
                            
from .taxonomy cimport Taxonomy

                           
__OBIDMS_COLUMN_CLASS__ = {}

cdef class DMS :
    
    @staticmethod
    cdef type get_column_class(obitype_t obitype):
        """
        Internal function returning the python class representing 
        a column for a given obitype.
        """
        return __OBIDMS_COLUMN_CLASS__[obitype][0]
    
    @staticmethod
    cdef type get_python_type(obitype_t obitype):
        """
        Internal function returning the python type representing 
        an instance for a given obitype.
        """
        return __OBIDMS_COLUMN_CLASS__[obitype][1]

    def __init__(self, object dms_name) :
        '''
        Constructor of a obitools3.dms.DMS instance.
        
            @param dms_name: The name of the DMS
            @type  dms_name: a `str` or a `bytes` instance   
        '''
        
        # Declarations
        cdef bytes dms_name_b = tobytes(dms_name):
                
        # Fill structure and create or open the DMS
        self._pointer = obi_dms(<const_char_p> dms_name_b)

        if self._pointer == NULL :
            raise Exception("Failed opening or creating an OBIDMS")

    
    def __dealloc__(self):
        """
        Destructor of the DMS instance.
        
        The destructor automatically call the `close` methode and
        therefore free all the associated memory.
        """
        
        self.close()
        self._pointer=NULL
        
    # name property getter
    @property
    def name(self):
        """
        Returns the name of the DMS instance
        """
        return bytes2str(self._pointer.dms_name)
        
    cpdef close(self) :
        """
        Closes the DNS instance and free the associated memory
        
        the `close` method is automatically called by the object destructor.
        """
        if (obi_close_dms(self._pointer)) < 0 :
            raise Exception("Problem closing an OBIDMS")



    