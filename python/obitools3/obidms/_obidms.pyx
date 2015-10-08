#cython: language_level=3

from pathlib import Path

from obitools3.utils cimport bytes2str, str2bytes

from .capi.obidms cimport obi_dms, \
                          obi_close_dms
from .capi.obidmscolumn cimport obi_column_get_data_type_from_name, \
                                obi_column_get_latest_version_from_name, \
                                obi_column_get_line_count_from_name, \
                                obi_column_get_nb_lines_used, \
                                obi_column_get_elements_names, \
                                obi_column_get_formatted_creation_date, \
                                obi_column_get_formatted_creation_date_from_name, \
                                obi_create_column, \
                                obi_clone_column, \
                                obi_open_column, \
                                obi_close_column
from .capi.obitypes cimport const_char_p, name_data_type


from ._obidms cimport OBIDMS
from ._obidms cimport OBIDMS_column

from ._obidmscolumn_int cimport OBIDMS_column_int, \
                                OBIDMS_column_int_writable

from ._obidmscolumn_float cimport OBIDMS_column_float, \
                                  OBIDMS_column_float_writable

from ._obidmscolumn_bool cimport OBIDMS_column_bool, \
                                 OBIDMS_column_bool_writable

from ._obidmscolumn_char cimport OBIDMS_column_char, \
                                 OBIDMS_column_char_writable

from ._obidmscolumn_idx cimport OBIDMS_column_idx, \
                                OBIDMS_column_idx_writable


cdef class OBIDMS :
    
    def __init__(self, str dms_name) :
        
        # Declarations
        cdef bytes dms_name_b
        
        # Format the character string to send to C function
        dms_name_b = str2bytes(dms_name)
        
        # Fill structure and create or open the DMS
        self.dms_name = dms_name
        self.pointer = obi_dms(<const_char_p> dms_name_b)
        # TODO: test pointer and raise Exception("Failed opening or creating an OBIDMS")


    cpdef close(self) :
        #TODO close all columns
        if (obi_close_dms(self.pointer)) < 0 :
            raise Exception("Problem closing an OBIDMS")


    cpdef dict list(self):
    
        # Declarations
        cdef object p
        cdef dict dms = {}
        cdef str column_name
        cdef bytes column_name_b
        cdef str data_type
        cdef str creation_date
        cdef obiversion_t latest_version
        cdef size_t line_count
        
        p = Path(self.dms_name+'.obidms')

        print("{:<25} {:<25} {:<25} {:<25}".format('-Column name-', 
                                                   '-Data type-', 
                                                   '-Latest version number-', 
                                                   '-Line count of latest version-')) 
                                                   #'-Creation date of latest version-'))
        for entry in p.iterdir():
            if entry.suffix == ".obicol":
                column_name = entry.stem
                column_name_b = str2bytes(column_name)
                dms[column_name] = {}
                data_type = bytes2str(name_data_type(obi_column_get_data_type_from_name(self.pointer, column_name_b)))
                latest_version = obi_column_get_latest_version_from_name(self.pointer, column_name_b)
                line_count = obi_column_get_line_count_from_name(self.pointer, column_name_b)

#                creation_date = bytes2str(obi_column_get_formatted_creation_date_from_name(self.pointer, column_name_b))    #TODO
#                print(creation_date)

                dms[column_name]['data_type'] = data_type
                dms[column_name]['latest_version'] = latest_version
                dms[column_name]['line_count'] = line_count
#                dms[column_name]['creation_date'] = creation_date
                print("{:<25} {:<25} {:<25} {:<25}".format(column_name, data_type, latest_version, line_count))

        return dms
     
     
    cpdef OBIDMS_column open_column(self,
                                    str column_name,
                                    bint create=False, 
                                    bint clone=False, bint clone_data=True,
                                    obiversion_t version_number=-1, 
                                    OBIType_t data_type= <OBIType_t> 0,
                                    size_t nb_lines=0, 
                                    size_t nb_elements_per_line=1, 
                                    str elements_names=None):
        
        # Declarations
        cdef OBIDMS_column column
        cdef bytes column_name_b
        
        # Format the character string to send to C function
        column_name_b = str2bytes(column_name)
        
        # Get the data type if not provided
        if not data_type :
            if create :
                raise Exception("A data type must be specified")
            else :
                data_type = obi_column_get_data_type_from_name(self.pointer, column_name_b)

        # Open the column with the right subclass depending on the data type and the mode (read-only or writable)        
        if data_type == 1 :
            if (create or clone) :
                column = OBIDMS_column_int_writable(self, column_name, 
                                                    create, clone, clone_data, 
                                                    version_number, data_type, 
                                                    nb_lines, nb_elements_per_line, 
                                                    elements_names)
            else :
                 column = OBIDMS_column_int(self, column_name, 
                                                 create, clone, clone_data, 
                                                 version_number, data_type, 
                                                 nb_lines, nb_elements_per_line, 
                                                 elements_names)
               
        elif data_type == 2 :
            if (create or clone) :
                column = OBIDMS_column_float_writable(self, column_name, 
                                                      create, clone, clone_data, 
                                                      version_number, data_type, 
                                                      nb_lines, nb_elements_per_line, 
                                                      elements_names)
            else :
                 column = OBIDMS_column_float(self, column_name, 
                                                   create, clone, clone_data, 
                                                   version_number, data_type, 
                                                   nb_lines, nb_elements_per_line, 
                                                   elements_names)

        elif data_type == 3 :
            if (create or clone) :
                column = OBIDMS_column_bool_writable(self, column_name, 
                                                     create, clone, clone_data, 
                                                     version_number, data_type, 
                                                     nb_lines, nb_elements_per_line, 
                                                     elements_names)
            else :
                 column = OBIDMS_column_bool(self, column_name, 
                                                  create, clone, clone_data, 
                                                  version_number, data_type, 
                                                  nb_lines, nb_elements_per_line, 
                                                  elements_names)

        elif data_type == 4 :
            if (create or clone) :
                column = OBIDMS_column_char_writable(self, column_name, 
                                                     create, clone, clone_data, 
                                                     version_number, data_type, 
                                                     nb_lines, nb_elements_per_line, 
                                                     elements_names)
            else :
                 column = OBIDMS_column_char(self, column_name, 
                                                  create, clone, clone_data, 
                                                  version_number, data_type, 
                                                  nb_lines, nb_elements_per_line, 
                                                  elements_names)
    
#         elif data_type == 5 :
#             if (create or clone) :
#                 column = OBIDMS_column_idx_writable(self, column_name, 
#                                                     create, clone, clone_data, 
#                                                     version_number, data_type, 
#                                                     nb_lines, nb_elements_per_line, 
#                                                     elements_names)
#             else :
#                  column = OBIDMS_column_idx(self, column_name, 
#                                             create, clone, clone_data, 
#                                             version_number, data_type, 
#                                             nb_lines, nb_elements_per_line, 
#                                             elements_names)
   
        else :
            raise Exception("Problem with the data type")
            
        return column



cdef class OBIDMS_column :

    # Should only be initialized through a subclass
    def __init__(self, 
                 OBIDMS dms, 
                 str column_name,
                 bint create, 
                 bint clone, bint clone_data,
                 obiversion_t version_number, 
                 OBIType_t type,
                 size_t nb_lines, 
                 size_t nb_elements_per_line, 
                 str elements_names):
        
        # Declarations
        cdef bytes column_name_b
        cdef bytes dms_name_b
        cdef bytes elements_names_b
        
        # Fill structure
        self.dms = dms
        self.data_type = bytes2str(name_data_type(type))
        self.column_name = column_name
        
        # Format the character strings to send them to C functions
        column_name_b = str2bytes(column_name)
        dms_name_b = str2bytes(self.dms.dms_name)
        
        # Create, clone or open column
        if create :
            if elements_names == None :  
                elements_names_b = column_name_b
            else :
                elements_names_b = str2bytes(elements_names)
            self.pointer = obi_create_column(self.dms.pointer, column_name_b, type, nb_lines, nb_elements_per_line, elements_names_b)
        else :
            if clone :
                self.pointer = obi_clone_column(self.dms.pointer, column_name_b, version_number, clone_data)
            else :
                self.pointer = obi_open_column(self.dms.pointer, column_name_b, version_number)
    
    
    def __iter__(self):
    
        # Declarations
        cdef list elements_names
        cdef str element_name
        cdef bint multiple_elements
        cdef object line               # TODO
        cdef size_t lines_used
        cdef size_t line_nb
        
        # Check if there are multiple elements per line anf if yes, get their names
        elements_names = self.get_elements_names()
        if len(elements_names) > 1 :
            multiple_elements = True
        else :
            element_name = elements_names[0]
        
        # Yield each line
        lines_used = obi_column_get_nb_lines_used(self.pointer)
        for line_nb in xrange(lines_used):
            if multiple_elements :
                line = []
                for element_name in elements_names :
                    line.append(self.get_item(line_nb, element_name))
            else :
                line = self.get_item(line_nb, element_name)
            yield line


    def __setitem__(self, size_t line_nb, object value):
        self.set_item(line_nb, "", value)

        
    def __getitem__(self, size_t line_nb):
        return self.get_item(line_nb, "")

    cpdef object get_item(self, size_t line_nb, str element_name):
        raise NotImplementedError

#    cpdef set_item(self, size_t line_nb, str element_name, object value):    TODO
#        raise NotImplementedError
    
    cpdef list get_elements_names(self):
        cdef bytes elements_names
        elements_names = obi_column_get_elements_names(self.pointer)
        return (bytes2str(elements_names)).split(';')
             
    cpdef str get_data_type(self):
        return self.data_type
    
    cpdef size_t get_nb_lines_used(self):
        return obi_column_get_nb_lines_used(self.pointer)
    
    cpdef str get_creation_date(self):
        return bytes2str(obi_column_get_formatted_creation_date(self.pointer))
    
    cpdef close(self):
        raise NotImplementedError
   
