#include <stdio.h>
#include <string.h>
int main() {
	int n;
	scanf("%d", &n);
    char s[6];
    sprintf(s, "%d", n);
    int len = strlen(s);
    int flag = 1;
    for(int i = 0; i < len >> 1; ++i) {
        if(s[i] != s[len - i - 1]) {
            flag = 0;
            break;
        }
    }
	if (flag) {
		printf("Y\n");
	} else {
		printf("N\n");
	}
	return 0;
}
