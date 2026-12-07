#ifndef __IO_H__
#define __IO_H__

int InitRC(void);
int CloseRC(void);
void WaitRC(int ms);
int RCKeyPressed(void);
int GetRCCode();

#endif
