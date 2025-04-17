# 操作系统 Lab2 实验报告

## 思考题

### Thinking 2.1
**请根据上述说明，回答问题：在编写的 C 程序中，指针变量中存储的地址被视为虚拟地址，还是物理地址？MIPS 汇编程序中 `lw` 和 `sw` 指令使用的地址被视为虚拟地址，还是物理地址？**
指针变量存储的地址是虚拟地址，MIPS中的lw, sw指令使用的也是虚拟地址。

### Thinking 2.2
**请思考下述两个问题：** 

**从可重用性的角度，阐述用宏来实现链表的好处。** 
可以将重复或相似的代码进行模块化处理，类似Java、C++语言中的泛型，方便程序的编写、代码逻辑的思考，提高可复用性。

**查看实验环境中的 `/usr/include/sys/queue.h`，了解其中单向链表与循环链表的实现，比较它们与本实验中使用的双向链表，分析三者在插入与删除操作上的性能差异**

- 单向链表的插入只需要修改前驱节点的指针，时间复杂度为O(1)。删除因需查找到目标节点，时间复杂度是O(n)，时间复杂度较高。

- 循环链表的插入时间复杂度也是O(1)，删除复杂度是O(n)，复杂度较高。

- 双向链表插入和删除时复杂度都是O(1)，可以实现高效的插入和删除，但是编码实现的逻辑复杂。

### Thinking 2.3

**请阅读 `include/queue.h` 以及 `include/pmap.h` ,将Page_list的结构梳理清楚，选择正确的展开结构。**
选择C结构，``Page_list``中应该存在一个指向后继节点的指针和一个指向前驱节点指针的二重指针，排除A；此外，里面应该嵌套一个指向结构体的指针，作为链表的头结点，排除B。

### Thinking 2.4

**请思考下面两个问题:**

**阅读上面有关 MIPS 4Kc TLB 的描述，从虚拟内存和多进程操作系统的实现角度，阐述 ASID 的必要性。**

ASID 是一个标识符，用于区分不同进程的地址空间。在 TLB 中，每个表项都包含一个 ASID 字段，这样在进行地址转换时，除了匹配虚拟页号（VPN）外，还需要匹配 ASID。这确保了即使两个进程使用相同的虚拟地址，它们的 TLB 表项也不会相互干扰，从而实现了地址空间的隔离。

**请阅读 MIPS 4Kc 文档《MIPS32® 4K™ Processor Core Family Software User’s Manual》的 Section 3.3.1 与 Section 3.4，结合 ASID 段的位数，说明 4Kc 中可容纳 不同的地址空间的最大数量**
ASID一共有8位，可容纳不同的地址空间的最大数量为 $2^8=256$ 个

### Thinking 2.5

**请回答下述三个问题：**

**tlb_invalidate和tlb_out的调用关系？**

``tlb_invalidate``调用``tlb_out``

**请用一句话概括tlb_invalidate的作用。**

通过调用`tlb_out`实现删除特定虚拟地址在TLB中的旧表项。

**逐行解释tlb_out中的汇编代码。**
```mips
LEAF(tlb_out)				 # 优化编译器的指令调度行为，避免不必要的指令重排序。
.set noreorder				 # 确保后续指令按照顺序执行，避免冒险（hazard）问题。
    mfc0    t0, CP0_ENTRYHI  # 将 CP0（Coprocessor 0）的 ENTRYHI 寄存器的值加载到普通寄存器 t0 中。
    mtc0    a0, CP0_ENTRYHI  # 将普通寄存器 a0 的值写入 CP0 的 ENTRYHI 寄存器。
    nop                      # 处理冒险（hazard），确保 mtc0 指令完成后再执行后续指令。
    tlbp                     # 根据 ENTRYHI 中的虚拟页号（VPN）查找 TLB 中的表项，并将匹配的索引存入 CP0_INDEX 寄存器。 
    nop                      # 处理冒险，确保 tlbp 指令完成后再执行后续指令。
    mfc0    t1, CP0_INDEX    # 获取 TLB 中匹配表项的索引。
.set reorder				 # 允许编译器对后续指令进行优化。
    bltz    t1, NO_SUCH_ENTRY    # 判断是否找到了匹配的 TLB 表项。如果未找到，跳转到 NO_SUCH_ENTRY。
.set noreorder               # 确保后续指令按照顺序执行，避免冒险问题。
    mtc0    zero, CP0_ENTRYHI    # 清空 ENTRYHI 寄存器，为后续的 TLB 操作做准备。  
    mtc0    zero, CP0_ENTRYLO0   # 清空 ENTRYLO0 寄存器，为后续的 TLB 操作做准备。
    mtc0    zero, CP0_ENTRYLO1   # 清空 ENTRYLO1 寄存器，为后续的 TLB 操作做准备。
    nop                          # 处理冒险，确保 mtc0 指令完成后再执行后续指令。
    tlbwi                        # 以 INDEX 寄存器中的值为索引，将当前 ENTRYHI 和 ENTRYLO0、ENTRYLO1 的值写入指定的 TLB 表项。
.set reorder					 # 允许编译器对后续指令进行优化。

NO_SUCH_ENTRY:
    mtc0    t0, CP0_ENTRYHI      # 恢复 ENTRYHI 的原始值。
    j       ra                   # 函数返回
END(tlb_out)					 # 标记函数 tlb_out 的结束。
```

### Thinking 2.6

**请结合 Lab2 开始的 CPU 访存流程与下图中的 Lab2 用户函数部分，尝试将函数调用与CPU访存流程对应起来，思考函数调用与CPU访存流程的关系**

1. 函数调用时，首先将函数参数压栈、写入内存，对应CPU访存的存储阶段。
2. 内存写入，访存阶段通过ALU计算栈指针偏移并完成空间分配，函数的局部变量分配内存。
3. 函数内部访问局部变量，属于CPU的加载操作。
4. 在函数返回时，CPU执行内存地址回退和栈指针的重置。

## 实验难点

**exercise 2.1**

可用内存大小为``memsize``，除以页面大小得出页数``npage``。

**exercise 2.2**

实现双向链表中在元素之后插入，区别在于插入位置是不是尾部：
- 在尾部插入的时候，直接设置elm的下一个元素为空即可；
- 在中间插入时，需要将elm的下一个元素设置为原先``listelm``的下一个元素，修改原本的``listelm``的下一个元素指向前一个元素``le_next``的指针``le_prev``。


**exercise 2.3**

注意ROUND宏的用法。ROUND宏可以将``freemem``按照页面大小``page_size``进行对齐。

**exercise 2.4**

使用了定义的链表宏，用``LIST_EMPTY``判断链表有无可用页；取走可以用的空闲空间后需删除此页。

**exercise 2.6**

对于二级页表的填写，流程为
1. 计算一级页目录入口``pgdir_entry = pgdir + PDX(va)``
2. 获取二级页表基地址``pgtable = KADDR(PTE_ADDR(*pgdir_entry))``
3. 計算二级页表入口``pgtable_entry = pgtable + PTX(va)``。
4. 将``*ppte``设置为页表项的地址。

**exercise 2.9**

根据提示，循环中调用``page_lookup``查找虚拟地址``va``在当前进程页表对应的页表项``*ppte``。如果找不到，需要为地址``va``分配物理页面。