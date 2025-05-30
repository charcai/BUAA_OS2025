# 操作系统 Lab5 实验报告

## Thinking
### Thinking 5.1
1. 可能导致的问题
- 缓存未及时写回：写入设备的数据可能只停留在 Cache 中，未及时刷新到设备，导致设备无法及时收到控制命令或数据。
- 设备状态不同步：设备的实际状态与内存中的缓存内容不一致，程序读取到的设备状态可能是过时的，影响设备驱动的正确性。
2. 不同设备的影响：
- 串口设备（如 UART）：
  - 串口通常用于实时通信，对时序要求高。如果写操作被缓存，数据不能及时发出，可能导致通信丢失或延迟，甚至死锁。
- IDE 磁盘：
  - 磁盘操作通常涉及数据块的写入和控制命令。如果写入被缓存，磁盘控制器无法及时响应，可能导致数据丢失、文件系统损坏或写入顺序错误。

### Thinking 5.2
- 一个磁盘块最多能存储 32 个文件控制块。
- 一个目录下最多能有 $(10 + 1024) * 32 = 33,088$ 个文件。
- 文件系统支持的单个文件最大为 $(10 + 1024) * 4096 = 4,236,288$ 字节（约 4MB）。

### Thinking 5.3
代码文件 `fsformat.c`，有如下定义：
```c
#define NBLOCK 1024 // The number of blocks in the disk.
```
每个磁盘块大小为 `BLOCK_SIZE`，在 fs.h 中定义为：
```c
#define BLOCK_SIZE 4096
```
所以，实验内核支持的最大磁盘大小为：`NBLOCK * BLOCK_SIZE` = `1024 * 4096` = 4194304 Byte = 4MB

### Thinking 5.4
- BLOCK_SIZE
  - 定义位置：fs.h
  - 含义：磁盘块的大小，单位为字节，通常为 4096。
  - 应用：文件系统中所有磁盘读写、分配、寻址等操作都以 BLOCK_SIZE 为基本单位。
- NBLOCK

  - 定义位置：fsformat.c
  - 含义：磁盘块的总数。
  - 应用：决定整个文件系统支持的最大磁盘容量。
- NDIRECT

  - 定义位置：fs.h
  - 含义：文件 inode 结构中直接块指针的数量。
  - 应用：决定文件可以直接寻址的数据块数量，影响小文件的访问效率。
- NINDIRECT

  - 定义位置：fs.h
  - 含义：一个间接块中可存储的块号数量，通常为 BLOCK_SIZE / 4。
  - 应用：决定单个文件通过间接块能寻址的数据块数量，影响大文件的最大支持容量。
- FILE2BLK

  - 定义位置：fs.h
  - 含义：每个磁盘块中可存储的文件控制块（struct File）数量。
  - 应用：用于目录项分配、目录文件的最大文件数计算等。

### Thinking 5.5
```c
#include <stdio.h>
#include <unistd.h>
#include <fcntl.h>

int main() {
    int fd = open("testfile.txt", O_CREAT | O_RDWR, 0666);
    if (fd < 0) {
        perror("open");
        return 1;
    }

    write(fd, "hello", 5);

    int pid = fork();
    if (pid == 0) {
        // 子进程
        char buf[10] = {0};
        lseek(fd, 0, SEEK_SET); // 回到文件开头
        read(fd, buf, 5);
        printf("child read: %s\n", buf);
        write(fd, "world", 5);
        close(fd);
    } else {
        // 父进程
        sleep(1); // 等待子进程写入
        char buf[10] = {0};
        lseek(fd, 0, SEEK_SET); // 回到文件开头
        read(fd, buf, 10);
        printf("parent read: %s\n", buf);
        close(fd);
    }
    return 0;
}
```

### Thinking 5.6
- File 结构体
  - 定义位置：`fs.h`
  - 作用：表示磁盘上的一个文件或目录的元数据（即文件控制块，FCB），对应磁盘上的物理实体。
  - 常见域：
    - `char f_name[MAXNAMELEN]`：文件名。
    - `u_int f_size`：文件大小（字节数）。
    - `u_int f_type`：文件类型（如普通文件/目录）。
    - `u_int f_direct[NDIRECT]`：直接块指针，指向数据块号。
    - `u_int f_indirect`：间接块指针，支持大文件。
    - 其他如权限、时间戳等。
  - 使用场景：文件系统在查找、创建、删除文件时，都会操作 File 结构体。它直接映射到磁盘上的文件控制块区域。
  
- Fd 结构体
  - 定义位置：`fs.h`
  - 作用：表示进程打开的一个文件（文件描述符），是内存中的数据结构，不对应磁盘上的物理实体。
  - 常见域：
    - `u_int fd_fileid`：文件唯一标识（通常与 File 结构体关联）。
    - `u_int fd_omode`：打开模式（只读、只写、读写等）。
    - `u_int fd_offset`：当前读写偏移量。
    - 其他如权限、引用计数等。
  - 使用场景：每个进程维护自己的文件描述符表，系统调用如 open、read、write、lseek 等都会用到 Fd 结构体。

- Filefd 结构体
  - 定义位置：`fs.h`
  - 作用：是 Fd 结构体的一个变体或扩展，通常用于 IPC 或文件系统服务通信时的数据封装，便于在用户态和内核态/服务端之间传递文件描述符相关信息。
  - 常见域：
    - `struct Fd fd`：嵌套的 Fd 结构体。
  - 使用场景：在文件系统服务与用户进程之间传递文件描述符信息时使用，属于内存数据结构，不对应磁盘实体。

### Thinking 5.7
1. 箭头说明
- 实线箭头
  - 表示直接的函数调用或同步的执行流程。
- 虚线箭头

  - 表示进程之间的事件触发、环境创建或异步通信。
- 带箭头的方框（IPC）

  - 表示进程间通信（IPC）的具体过程。比如 ipc_send(fsreq)、ipc_send(dst_va)，这些是通过内核提供的 IPC 机制实现的消息传递，通常涉及系统调用和内核调度。
- 操作系统在文件系统服务中使用的进程间通信为IPC方式。
  
## 难点
- 完成读写IDE磁盘时需手动分割发送sector number的各位
- 需要记忆常用的宏

## 体会
通过Lab5实验，我学会了操作系统中文件系统的原理与操作、调用方式，对操作系统运行原理有了更深的理解与掌握。