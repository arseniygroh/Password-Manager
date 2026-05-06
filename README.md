# *Password Manager*
This report describes the implementation of the **Password Manager** utility program, featuring direct writes to video memory `0xB800` and saving encrypted data to disk.

## Program Description
Upon starting the program, the user sees a menu where they need to enter a master password, which will be used for data encryption. 
There are specific requirements for the password: it cannot be empty and cannot exceed 24 characters in length.

## Core Functionality:
- **Operations:** The user can add an entry, as well as delete or edit an item. All these operations work with the `entries` array. There is also a search operation; to use it, the user must enter a substring of the website name to search by. All found items will be highlighted on the screen. After every addition, deletion, or edit, the array is encrypted, and all elements are written to the file.
- **Graphical Interface:** Implemented via direct writes to video memory. Thanks to the interface, the user doesn't need to figure out the index of the item they want to delete or edit. All you need to do is simply hover over the entry and press A (add), E (edit), D (delete), or S (search), and a convenient menu with all the necessary input fields will appear in front of you.
- **Security:** All data is encrypted using an XOR algorithm, which encrypts each element in the array byte by byte before the data is saved to disk.

## Concepts Used
Many concepts were utilized during the execution of the project: 
- **Registers:** We used them to store important intermediate data during calculations, as iteration counters for loops, and as pointers to retrieve values from the array. Also, for storing the addresses of variables located in the `.DATA` segment.
- **Stack:** It was involved in every procedure call, as all parameters and the return address are stored there. Also, to avoid cluttering the state of the registers, we pushed them to the stack at the beginning of procedures.
- **Interrupts:** Used to exit the program; `int 16h` was used to read keyboard input.
- **Video Memory:** The entire graphical interface was built on this concept. We used video memory to display the `entries` array as a convenient list. Additionally, we output passwords as asterisks; their length is fixed so that the password cannot be guessed by its length. You can only view the actual password by pressing R or r (reveal), which will show you the real password.

## Memory Organization Scheme
| Address (Segment) | Data Block / Description | Typical Access | Purpose |
|:--- |:--- |:--- |:--- |
| **B800h** | **Video Memory (VRAM)** | **WRITE** | Direct output of characters and color attributes. |
| **SS** | **Program Stack** | **READ-WRITE** | Saving return addresses and register context. |
| **CS** | **Code Segment** | **READ** | Execution of instructions by the processor. |
| **DS** | **Program State** | **READ-WRITE** | Managing loop logic and counters. |
| **DS** | **Entries Array** (`entries`) | **READ-WRITE** | Main database storage for 100 objects. |
| **DS** | **Master Password** | **READ-WRITE** | Storing the key for XOR transformations. |
| **DS** | **Static Strings** | **READ** | Text resources for the interface. |
| **DS** | **Input Buffers** | **READ-WRITE** | Temporary formation of records before saving. |
| **DS** | **Search Mask** | **READ-WRITE** | Flags for visual highlighting. |

## Analysis "Approach A vs Approach B"
**XOR with a cyclic key vs XOR with a repeating fixed-length key block**

We decided to implement encryption using division and use the remainder as the index for the master password; this completely secures us from going beyond the password boundaries. Since the password can be a maximum of 24 bytes, and the array is 8000 bytes in size. We understand that the division operation requires many processor cycles, but in our opinion, it is better than allocating additional memory for an expanded password.

**Password masking: hiding only by attribute vs a separate display buffer** 

We decided to mask passwords by displaying asterisks on the screen, meaning the normal password is saved in the array, but the user sees asterisks in front of them, which, as we mentioned, are of a fixed length. There was an option to do it simpler - just set the text color to be the same as the background color. But after consulting, we decided that this was not a very good idea because anyone could simply highlight the password with the mouse and read it.

**Integrity check: header with a magic number vs checksum**

We decided to handle this point using a magic header, meaning we added a 4-byte string, in our case `PWM\x1A`, to the beginning of the file. When the `load_file` procedure is called, we read and decrypt these 4 bytes; if they match the header, then the password is correct, and we continue loading from the file. If not, we throw an error to the user. Why did we choose this approach and not a checksum? It takes longer because we would need to run through the entire file completely and add the bytes; moreover, it is not very reliable with half-empty arrays.

## Team 
- Arsenii Hrokh - a.hrokh@ukma.edu.ua
- Oleksandr Zaionchkivskyi - o.zaionchkivskyi@ukma.edu.ua

## Retrospective 
Personally, I liked our joint work with Oleksandr; we worked hard, so we were always ahead of the tasks set in the checkpoints. The only thing I would probably redo on my end is the `search_entries` procedure since I made it not very convenient for outputting or highlighting the found entries. This procedure wrote the found elements into a completely new and, in my opinion, inappropriate `found_entries` array, for which I also allocated 8000 bytes. Oleksandr wrote the `draw_list` procedure, which worked exclusively with the `entries` array. Now, I would simply store the indices of the found objects so that they could be easily highlighted on the user's screen. (Arsenii Hrokh)

I was also pleased to collaborate with Arsenii on this project; however, from my point of view, some points could be improved: 

Use more constants. Currently, in many places, especially when outputting strings, we use "magic numbers". This makes checking and debugging difficult, as you have to look for the corresponding string in a large amount of code.   

Implement dynamic memory management. This program has clearly defined sizes for arrays - 100 entries. It would be a good idea not to strictly limit the user and not use extra memory when it is not needed.

Make error handling more flexible. Currently, when most errors occur, the program displays a message and stops. It would be better to implement options for retries or taking a step back.

Add procedures for specific tasks. In our version, there is code duplication in some procedures, which could have been avoided by creating special "utilities". For example, for the input and edit forms. (Oleksandr Zaionchkivskyi)

## Role Description
- Student Arsenii Hrokh was responsible for the master password input procedures, XOR encryption/decryption, saving the file with a header, and managing the entries array.
- Student Oleksandr Zaionchkivskyi implemented the authentication screen, displaying the main list, visual password revealing, input forms, keyboard navigation, and command dispatching.

Code integration went relatively well since we started it earlier than prescribed in the checkpoints. We encountered some problems; for example, if an issue arose during reading from or writing to the file, the user didn't see this error because it was hidden under the graphical interface. Therefore, before outputting an error, we cleared the screen so the user could read it. There was also another problem with the files - the program simply froze during saving/reading from the file. This was because there was an error in the XOR encryption algorithm where the remainder from the division simply didn't fit into an 8-bit register. 

