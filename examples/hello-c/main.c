/*
 * Hello World — ZX Spectrum Next / z88dk
 * Build: zcc +zxn -O2 -o main.bin main.c && bin2tap main.bin main.tap 32768
 *
 * z88dk target +zxn handles startup, stdio and memory layout automatically.
 */

#include <stdio.h>

int main(void)
{
    printf("Hello, Spectrum Next!\n");
    printf("C is working via z88dk.\n");

    /* hang — keep program alive */
    while (1);

    return 0;
}
