#cython: language_level=3

from obitools3.utils   cimport bytes2str, str2bytes

from .capi.obitaxonomy cimport obi_read_taxonomy, \
                               obi_close_taxonomy, \
                               obi_taxo_get_taxon_with_taxid, \
                               write_rankidx, \
                               write_taxonomyidx, \
                               write_nameidx

from ._obidms cimport OBIDMS

from cpython.pycapsule cimport PyCapsule_New, PyCapsule_GetPointer
from logging import raiseExceptions


cdef class OBI_Taxonomy :

    # TODO function to import taxonomy?

    def __init__(self, OBIDMS dms, str name) :
        
        self._dms = dms
        self._name = name
        self._pointer = obi_read_taxonomy(dms._pointer, str2bytes(name), True)    # TODO discuss
        # TODO if not found in DMS, try to import?
        
    
    def __getitem__(self, object ref):
        
        cdef ecotx_t* taxon_p
        cdef object   taxon_capsule
        
        if type(ref) == int :
            taxon_p = obi_taxo_get_taxon_with_taxid(self._pointer, ref)
            taxon_capsule = PyCapsule_New(taxon_p, NULL, NULL)
            return OBI_Taxon(taxon_capsule)
        else :
            raise Exception("Not implemented")
        
    
    cpdef close(self) :
        if (obi_close_taxonomy(self._pointer) < 0) :
            raise Exception("Error closing the taxonomy")
    
    
    cpdef _write(self, str prefix) :
        if (write_rankidx(self._dms._pointer, self._pointer, str2bytes(prefix)) < 0) :
            raise Exception("Error writing the taxonomy rank file")
        if (write_taxonomyidx(self._dms._pointer, self._pointer, str2bytes(prefix)) < 0) :
            raise Exception("Error writing the taxonomy taxa file")
        if (write_nameidx(self._dms._pointer, self._pointer, str2bytes(prefix)) < 0) :
            raise Exception("Error writing the taxonomy taxa file")


cdef class OBI_Taxon :    # TODO dict subclass?

    def __init__(self, object taxon_capsule) :
        self._pointer = <ecotx_t*> PyCapsule_GetPointer(taxon_capsule, NULL)
        if self._pointer == NULL :
            raise Exception("Error reading the taxonomy")

    # name property getter
    @property
    def name(self):
        return bytes2str(self._pointer.name)
    
    # taxid property getter
    @property
    def taxid(self):
        return self._pointer.taxid

    # rank property getter
    @property
    def rank(self):
        return self._pointer.rank
   
    # farest property getter
    @property
    def farest(self):
        return self._pointer.farest

    # parent property getter
    @property
    def parent(self):
        cdef object parent_capsule
        parent_capsule = PyCapsule_New(self._pointer.parent, NULL, NULL)
        return OBI_Taxon(parent_capsule)

    def __repr__(self):
        d = {}
        d['taxid']   = self.taxid
        d['name']    = self.name
        d['parent']  = self.parent.taxid
        d['farest']  = self.farest
        return str(d)
    
    
    
