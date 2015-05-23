/****************************************************************************
 * OBIIntColumn header file                                                 *
 ****************************************************************************/
 
/**
 * @file obiintcolumn.h
 * @author Celine Mercier
 * @date 11 May 2015
 * @brief Header file for the OBIIntColumn structure.
 */

#ifndef OBIINTCOLUMN_H_
#define OBIINTCOLUMN_H_
 
#include <stdio.h>
#include <stdlib.h>

#include "obicolumn.h"


/**
 * @brief OBIIntColumn stucture.
 */

typedef struct OBIIntcolumn {

} OBIIntColumn_t, *OBIIntColumn_p;

/**
 * @brief Reads a memory block from an OBIIntColumn file.
 *
 * @param OBIIntColumn The OBIColumn that should be read.
 * @return A pointer on the first element of the block.
 */

int* readMemoryBlock(int* OBIIntcolumn, int startingPosition, int memoryBlockSize);


/**
 * @brief Writes a memory block line by line at the end of a file.
 */

void writeMemoryBlock(int* OBIIntcolumn, int memoryBlockSize, char* fileName);


/**
 * @brief Returns one line of an OBIColumn.
 */

int readLine(int line);


/**
 * @brief Creates a new file for a new version of the OBIColumn.
 */

void newColumn(OBIIntcolumn* column);


/**
 * @brief malloc for OBIIntColumn.
 */

int* OBIIntMalloc();


/**
 * @brief realloc for OBIIntColumn.
 */

int* OBIIntRealloc();


/**
 * @brief free for OBIIntColumn.
 */

void OBIIntFree();


#endif /* OBIINTCOLUMN_H_ */
