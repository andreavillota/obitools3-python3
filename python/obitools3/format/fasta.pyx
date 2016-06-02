cimport cython

cdef class FastaFormat:
	
	def __init__(self, list tags=[], bint printNAKeys=False):
		self.headerFormater = HeaderFormat(True,
										   tags,
										   printNAKeys)

		self.sequenceBufferLength=1000
		self.sequenceBuffer = cvarray(shape=(1000,),
									  itemsize=sizeof(char), 
									  format="c",
									  mode="c",
									  allocate_buffer=True)
	@cython.boundscheck(False)	
	def __call__(self, dict data):
		cdef bytes brawseq      = <bytes> data['sequence']
		cdef size_t lseq        = len(brawseq)
		cdef size_t needed_size = lseq + 1
		cdef char[:] seq
		cdef char[:] fasta
		cdef size_t k=0
		needed_size += needed_size/ 50
		
		if needed_size > self.sequenceBufferLength:
			self.sequenceBufferLength=needed_size
			self.sequenceBuffer = cvarray(shape=(needed_size,),
										  itemsize=sizeof(char), 
										  format="c",
										  mode="c",
										  allocate_buffer=True)
			
		seq   = brawseq
		fasta = self.sequenceBuffer
		
		for i in range(0,lseq,60):
			if i+60 <= lseq:
				fasta[k:(k+60)]=seq[i:(i+60)]
				fasta[k+60]='\n'
				k+=61
			else:
				fasta[k:(k+lseq-i)]=seq[i:lseq]
				k+=lseq-i
				
		
				
			
		
		
		
		