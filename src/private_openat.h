/**
 * @file private_openat.h
 * @author Celine Mercier
 * @date 15 June 2015
 * @brief Header file for a replacement function for openat.
 */

#ifndef PRIVATE_OPENAT_H_
#define PRIVATE_OPENAT_H_

#define MAX_PATH_LEN 4096

/**
 * @brief Replacement function for openat() : open a file relative to a directory file descriptor.
 *
 * @param directory_file_descriptor the file descriptor for the directory in which the file should be opened
 * @param path_name the path name for the file, relative to directory_file_descriptor
 * @param flags the access modes
 *
 * @return the file descriptor of the opened file
 *
 * @since June 2015
 * @author Celine Mercier (celine.mercier@metabarcoding.org)
 */
int private_openat(int directory_file_descriptor, const char* path_name, int flags);

#endif /* PRIVATEOPENAT_H_ */
