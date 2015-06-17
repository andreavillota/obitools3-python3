
#include <fcntl.h>
#include <string.h>
#include <stdio.h>

#include "private_openat.h"


int private_openat(int directory_file_descriptor, const char* path_name, int flags)
{
	int file_descriptor;

	char full_path[MAX_PATH_LEN];

	fcntl(directory_file_descriptor, F_GETPATH, full_path);
	strlcat(full_path, "/", MAX_PATH_LEN);
	strlcat(full_path, path_name, MAX_PATH_LEN);

	file_descriptor = open(full_path, flags);

	return file_descriptor;
}
