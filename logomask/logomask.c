/*
 * logomask - d-box2 linux project
 *
 * (C) 2009 by SnowHead
 * (C) 2018 by GetAway
 * Copyright (C) 2026 Tuxbox-Project (fixes)
 *
 * This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; either version 2 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program; if not, write to the Free Software
 * Foundation, Inc., 675 Mass Ave, Cambridge, MA 02139, USA.
 *
 */

/*
 Options:
 -d	Debugmode: Don't fork, additionally generate debugging messages

 Signal handling:

  SIGUSR1:         Toggles debug mode
*/

#ifdef HAVE_CONFIG_H
#include <config.h>
#endif
#include <string.h>
#include <time.h>
#include <signal.h>
#include <fb_device.h>
#include "logomask.h"
#include "gfx.h"
#include "util.h"

extern int FSIZE_BIG;
extern int FSIZE_MED;
extern int FSIZE_SMALL;

int fb, rc, pid;

struct fb_fix_screeninfo fix_screeninfo;
struct fb_var_screeninfo var_screeninfo;

#define CL_VERSION  "1.53"
#define MAX_MASK 16

//					TRANSP,	BLACK,	RED, 	GREEN, 	YELLOW,	BLUE, 	MAGENTA, TURQUOISE,
//					WHITE, 	GRAY, 	LRED,	LGREEN,	LYELLOW,LBLUE,	LMAGENTA,LTURQUOISE
unsigned char
			rd[]={	0x00,	0x00,	0x80,	0x00,	0x80,	0x00,	0x80,	0x00,
					0xFF,	0x80,	0xFF,	0x00,	0xFF,	0x00,	0xFF,	0x00
				 },
			gn[]={	0x00,	0x00,	0x00,	0x80,	0x80,	0x00,	0x00,	0x80,
					0xFF,	0x80,	0x00,	0xFF,	0xFF,	0x00,	0x00,	0xFF
				 },
			 bl[]={	0x00,	0x00,	0x00,	0x00,	0x00,	0x80,	0x80,	0x80,
					0xFF,	0x80,	0x00,	0x00,	0x00,	0xFF,	0xFF,	0xFF
			     },
			 tr[]={	0x00,	0xFF,	0xFF,	0xFF,	0xFF,	0xFF,	0xFF,	0xFF,
					0xFF,	0xFF,	0xFF,	0xFF,	0xFF,	0xFF,	0xFF,	0xFF
				  };

unsigned char *lfb = 0, *lbb = 0;
char tstr[BUFSIZE];
int xpos=0,ypos=0,sdat=0,big=0,secs=1;
int wxh, wyh;
gpixel lpix;
/* written by the signal handler, read by the main loop: the signal that ends
   logomask, and the debug switch */
static volatile sig_atomic_t quit=0, debug=0;

/* Notes the signal and passes it on to the command that runs; the main loop
   does the rest. */
void signal_handler(int signum)
{
	if (signum == SIGUSR1) {
		debug = !debug;
		return;
	}
	if (!quit) {
		quit = signum;
		/* so that a command the main loop waits for does not hold up the end */
		cmd_signal(signum);
	}
}

/* cmd_open(), but no new command once a signal asked for the end */
static FILE *run_cmd(const char *cmd)
{
	FILE *fh;

	if (quit)
		return NULL;
	fh = cmd_open(cmd);
	/* a signal that came in before the command started has not reached it */
	if (fh && quit)
		cmd_signal(quit);
	return fh;
}

void TrimString(char *strg)
{
char *pt1=strg, *pt2=strg;

	while(*pt2 && *pt2<=' ')
	{
		++pt2;
	}
	if(pt1 != pt2)
	{
		do
		{
			*pt1=*pt2;
			++pt1;
			++pt2;
		}
		while(*pt2);
		*pt1=0;
	}
	while(strlen(strg) && strg[strlen(strg)-1]<=' ')
	{
		strg[strlen(strg)-1]=0;
	}
}

int Read_Neutrino_Cfg(char *entry)
{
FILE *nfh;
char *cfptr=NULL;
int rv=-1;

	if((nfh=fopen(NCF_FILE,"r"))!=NULL)
	{
		tstr[0]=0;

		while((!feof(nfh)) && ((strstr(tstr,entry)==NULL) || ((cfptr=strchr(tstr,'='))==NULL)))
		{
			fgets(tstr,500,nfh);
		}
		if(!feof(nfh) && cfptr)
		{
			++cfptr;
			if(sscanf(cfptr,"%d",&rv)!=1)
			{
				rv=-1;
			}
			if (debug)
				printf("%s\n%s=%s -> %d\n",tstr,entry,cfptr,rv);
		}
		fclose(nfh);
	}
	return rv;
}

void xscal(int *xp, int *xw, int sxp, int sxw, double scal)
{
	int xe=sxp+sxw,lxp,lxw;

	lxp=sxp;
	if(sxp<wxh)
		lxp=wxh-(wxh-sxp)*scal;
	else
		lxp=wxh+(sxp-wxh)*scal;
	if(lxp<0)
		lxp=0;
	if(lxp>=var_screeninfo.xres)
		lxp=var_screeninfo.xres-1;
	if(xe<wxh)
		xe=wxh-(wxh-xe)*scal;
	else
		xe=wxh+(xe-wxh)*scal;
	if(xe<0)
		xe=0;
	if(xe>=var_screeninfo.xres)
		xe=var_screeninfo.xres-1;
	lxw=xe-lxp;
	if((lxp+lxw)>=var_screeninfo.xres)
		lxw=var_screeninfo.xres-lxw-1;
	*xp=lxp;
	*xw=lxw;
}

void yscal(int *yp, int *yw, int syp, int syw, double scal)
{
	int ye=syp+syw,lyp,lyw;

	lyp=syp;
	if(syp<wyh)
		lyp=wyh-(wyh-syp)*scal;
	else
		lyp=wyh+(syp-wyh)*scal;
	if(lyp<0)
		lyp=0;
	if(lyp>=var_screeninfo.yres)
		lyp=var_screeninfo.yres-1;
	if(ye<wyh)
		ye=wyh-(wyh-ye)*scal;
	else
		ye=wyh+(ye-wyh)*scal;
	if(ye<0)
		ye=0;
	if(ye>=var_screeninfo.yres)
		ye=var_screeninfo.yres-1;
	lyw=ye-lyp;
	if((lyp+lyw)>=var_screeninfo.yres)
		lyw=var_screeninfo.yres-lyw-1;
	*yp=lyp;
	*yw=lyw;
}

/* The masks of the current channel: position and size for each 4:3 display
   mode and aspect ratio, and which of the masks hold values. */
static int xp[4][MAX_MASK][8],yp[4][MAX_MASK][8],xw[4][MAX_MASK][8],yw[4][MAX_MASK][8],valid[MAX_MASK],nmsk=0;
/* the modes the masks on the screen are painted for; -1 says that none is on
   the screen */
static int omode=-1,omode43=1;

/* Takes the masks off the screen, at the place where the last paint put them. */
static void clear_masks(void)
{
	int m,i,j,xxp,xxw,yyp,yyw;
	gpixel cmc;

	if(omode<0)
		return;
	make_color(TRANSP, &cmc);
	for(m=0; m<nmsk; m++)
	{
		xxw=xw[omode43][m][omode];
		/* a mask that is switched off has a negative width and is not on the
		   screen */
		if(valid[m] && xxw>0)
		{
			xxp=xp[omode43][m][omode];
			yyp=yp[omode43][m][omode];
			yyw=yw[omode43][m][omode];
			RenderBox(xxp, yyp, xxp+xxw, yyp+yyw, FILL, &cmc);
			for(i=0;i<=yyw;i++)
			{
				j=(yyp+i)*fix_screeninfo.line_length+(xxp<<2);
				if((j+(xxw<<2))<=fix_screeninfo.line_length*var_screeninfo.yres)
				{
					memcpy(lfb+j, lbb+j, xxw<<2);
				}
			}
		}
	}
	omode=-1;
}

/******************************************************************************
 * logomask Main
 ******************************************************************************/

int main (int argc, char **argv)
{
	int i,j,m,found,mask=0,test=0,pmode=0,pmode43=1,mchanged=1,mchanged43=1,cchanged=2,mwait,tv,idok;
	unsigned char lastchan[20]="", actchan[20]=""/*,channel[128]=""*/;
	int xxp,xxw,yyp,yyw;
	gpixel tp, cmc, mc[MAX_MASK];
	double sc131=1.16666666667, sc132=1.193, sc23=1.33333333333;
	FILE *fh, *f, *pidfp;
	char *cpt1,*cpt2;
	int opt;
	const char wget[] = "/bin/wget";
	struct stat stat_buf;
	int have_bb_wget = 0;
	int isLink_wget = !lstat(wget, &stat_buf) && S_ISLNK(stat_buf.st_mode);

		if (isLink_wget) {
			char buf[128];
			realpath(wget, buf);
			if (strstr(buf, "busybox") != NULL) {
				have_bb_wget = 1;
			}
		}

		while ((opt = getopt(argc, argv, "dt")) > 0) {
			switch (opt) {
			case 'd':
				debug = 1;
				break;
			case 't':
				test = 1;
				break;
			default:
				fprintf(stderr,
					"Usage: %s [-d]\n"
					"-d : debug mode\n"
					"-t : test mode\n"
					"\n", argv[0]);
				return EXIT_FAILURE;
			}
		}
		/* SIGUSR1 toggles debug from here on; whether to fork is settled now */
		int foreground = debug;
		signal(SIGTERM, signal_handler);
		signal(SIGUSR1, signal_handler);

		int existing_pid = logomask_pid(PID_FILE);
		if (existing_pid) {
			fprintf(stderr, "Running instance with PID %d.\n", existing_pid);
			exit(EXIT_FAILURE);
		}
#if HAVE_CST_HARDWARE
		printf("logomask Version %s for Coolstream\n",CL_VERSION);
#elif HAVE_ARM_HARDWARE
		printf("logomask Version %s for Armbox\n",CL_VERSION);
#elif HAVE_MIPS_HARDWARE
		printf("logomask Version %s for Mipsel\n",CL_VERSION);
#else
		printf("logomask Version %s\n",CL_VERSION);
#endif
		if((mwait=Read_Neutrino_Cfg("timing.infobar_tv"))<0) {
			/* for compatibility */
			if((mwait=Read_Neutrino_Cfg("timing.infobar"))<0)
				mwait=6;
		}
		if((tv=Read_Neutrino_Cfg("video_Format"))<0)
			tv=3;
		--tv;

		/* open Framebuffer */
		fb=open(FB_DEVICE, O_RDWR);
		if (fb < 0)
			fb=open(FB_DEVICE_FALLBACK, O_RDWR);

		if (fb < 0) {
			perror("logomask <open framebuffer>");
			exit(1);
		}

		if(ioctl(fb, FBIOGET_FSCREENINFO, &fix_screeninfo) == -1)
		{
			printf("logomask <FBIOGET_FSCREENINFO failed>\n");
			return -1;
		}
		if(ioctl(fb, FBIOGET_VSCREENINFO, &var_screeninfo) == -1)
		{
			printf("logomask <FBIOGET_VSCREENINFO failed>\n");
			return -1;
		}
		
		if((lfb = (unsigned char*)mmap(0, fix_screeninfo.smem_len, PROT_READ | PROT_WRITE, MAP_SHARED, fb, 0)) == MAP_FAILED)
		{
			printf("logomask <mapping of Framebuffer failed>\n");
			return -1;
		}

	//init backbuffer

		if(!(lbb = malloc(fix_screeninfo.line_length*var_screeninfo.yres)))
		{
			printf("logomask <allocating of Backbuffer failed>\n");
			munmap(lfb, fix_screeninfo.smem_len);
			return -1;
		}

		memset(lbb, 0, fix_screeninfo.line_length*var_screeninfo.yres);

		/* Go to the background only here: a start that fails in the checks above
		   ends with an error status and leaves no PID file. */
		if (!foreground) {
			/* the checks took time: another logomask may have started meanwhile */
			if ((existing_pid = logomask_pid(PID_FILE))) {
				fprintf(stderr, "Running instance with PID %d.\n", existing_pid);
				exit(EXIT_FAILURE);
			}
			/* output still in the buffers would be written by both processes */
			fflush(NULL);
			/* the daemon waits at this pipe for the go of its parent */
			int gate[2];
			char go = 0;
			if (pipe(gate) == -1) {
				perror("pipe");
				return -1;
			}
			pid_t pid = fork();
			switch (pid) {
			case -1: /* can't fork */
				perror("fork");
				return -1;
			case 0: /* child, process becomes a daemon */
				close(gate[1]);
				if (setsid() == -1) {
					perror("setsid");
					return -1;
				}
				chdir("/");
				/* Without its PID file nothing finds the daemon to stop it: it starts
				   work when the parent says that the file is written, and ends when
				   the pipe closes without that. */
				while ((i = read(gate[0], &go, 1)) == -1 && errno == EINTR)
					;
				close(gate[0]);
				if (i != 1)
					return -1;
				break;
			default: /* parent returns to calling process */
				close(gate[0]);
				f = fopen(PID_FILE, "w");
				/* returning without the go ends the daemon */
				if (!f || fprintf(f, "%d\n", pid) < 0 || fclose(f)) {
					perror("logomask <write PID file>");
					return -1;
				}
				/* the go; a daemon that is gone must not end its parent by SIGPIPE */
				signal(SIGPIPE, SIG_IGN);
				if (write(gate[1], &go, 1) != 1) {
					perror("logomask <start daemon>");
					unlink(PID_FILE);
					return -1;
				}
				return 0;
			}
		}

	// if problem with config file return from plugin
		wxh=var_screeninfo.xres>>1;
		wyh=var_screeninfo.yres>>1;

		while(!quit)
		{
			sleep(1);
			if(quit)
				break;
			/* what this pass reads says whether a mode has changed */
			mchanged=0;
			mchanged43=0;
			i=0;
			if (have_bb_wget)
				fh=run_cmd("wget -Y off -q -O - http://localhost/control/zapto?statussectionsd");
			else
				fh=run_cmd("wget -q -o /dev/null -Y off -O - http://localhost/control/zapto?statussectionsd");

			if(fh!=NULL)
			{
				if(fgets(tstr,500,fh))
				{
					TrimString(tstr);
					if(strlen(tstr))
					{
						sscanf(tstr,"%d",&i);
					}
				}
				cmd_close(fh);
				if (debug)
					printf("[logomask] (Sectionsd scanning is active: %i)\n", i);
			}

			if(i!=1)
				continue;
			if((fh=run_cmd("pzapit -var"))!=NULL)
			{
				if(fgets(tstr,500,fh))
				{
					TrimString(tstr);
					if(strlen(tstr))
					{
						/* an answer that names none of the eight aspect ratios the
						   masks are stored for counts as no answer */
						if((i=mode_number(tstr,7))>=0)
						{
							mchanged=(pmode!=i);
							pmode=i;
						}
					}
				}
				cmd_close(fh);
			}

			if(tv>1)
			{
				if((fh=run_cmd("pzapit -vm43"))!=NULL)
				{
					if(fgets(tstr,500,fh))
					{
						TrimString(tstr);
						if(strlen(tstr))
						{
							/* likewise for the four 4:3 display modes */
							if((i=mode_number(tstr,3))>=0)
							{
								mchanged43=(pmode43!=i);
								pmode43=i;
							}
						}
					}
					cmd_close(fh);
				}
				if (debug)
					printf("[logomask] get pmode43 = %d\n", pmode43);
			}

			tstr[0]=0;
			idok=0;
			if((fh=run_cmd("pzapit -gi"))!=NULL)
			{
				if(fgets(tstr, BUFSIZE, fh))
				{
					TrimString(tstr);
					if((cpt1=strchr(tstr,' '))!=NULL)
						*cpt1=0;
				}
				cmd_close(fh);
				/* an answer that is empty or too long for a channel id says nothing
				   about the channel: what is shown stays */
				if(strlen(tstr) && strlen(tstr)<sizeof(actchan))
				{
					idok=1;
					strcpy(actchan,tstr);
					cchanged=(cchanged==2)?3:((mchanged43 || (strcmp(actchan,lastchan))?1:0));
					if(mchanged || cchanged)
					{
						found=0;
						if(cchanged)
						{
							if(cchanged==1)
							{
								/* in steps: a signal that came in before the wait
								   does not interrupt it */
								for(i=(mchanged43)?3:mwait; i>0 && !quit; i--)
									sleep(1);
								if(quit)
									continue;
							}
							cchanged=1;
						}
						if(access("/tmp/.logomask_pause",0)!=-1)
							continue;
						clear_masks();
						mask=0;
						
					if((fh=fopen(CFG_FILE,"r"))!=NULL)
					{
						strcpy(lastchan,actchan);
						found=0;
						/* zapit answers 0 when there is no current channel: no masks then */
						while(strcmp((char *)actchan,"0") && fgets(tstr, BUFSIZE, fh) && !found)
						{
							TrimString(tstr);
							if(strlen(tstr))
							{
								if(chan_line(tstr,(char *)actchan))
								{
									mask=1;
									nmsk=0;
									cpt2=strstr(tstr,",MC");
									if((cpt1=strchr(tstr,','))!=NULL)
									{
										/* a line can hold more masks than there is room for */
										while(cpt1 && nmsk<MAX_MASK)
										{
											valid[nmsk]=0;
											if(cpt2 && sscanf(cpt2+1,"MC%8x",&tp)==1)
											{
												cmc.lpixel=tp.lpixel;
												cpt2=strchr(cpt2+1,',');
											}
											else
											{
												make_color(BLACK, &cmc);
											}
											for(i=0; i<8 && cpt1; i++)
											{
												cpt1++;
												if(sscanf(cpt1,"%d,%d,%d,%d",&xxp,&xxw,&yyp,&yyw)==4)
												{
													xp[1][nmsk][i]=xxp;
													xw[1][nmsk][i]=xxw;
													yp[1][nmsk][i]=yyp;
													yw[1][nmsk][i]=yyw;
													if(tv>1)
													{ // todo 14:9-Fernseher beruecksichtigen
														// Pan & Scan
														xscal(&(xp[0][nmsk][i]),&(xw[0][nmsk][i]),xxp,xxw,sc23);
														yscal(&(yp[0][nmsk][i]),&(yw[0][nmsk][i]),yyp,yyw,sc23);
														// Vollbild
														xscal(&(xp[2][nmsk][i]),&(xw[2][nmsk][i]),xxp,xxw,sc23);
														yp[2][nmsk][i]=yyp;
														yw[2][nmsk][i]=yyw;
														// Pan & Scan 14:9
														xscal(&(xp[3][nmsk][i]),&(xw[3][nmsk][i]),xxp,xxw,sc131);
														yscal(&(yp[3][nmsk][i]),&(yw[3][nmsk][i]),yyp,yyw,sc132);
													}
													mc[nmsk].lpixel=cmc.lpixel;
													found=1;
													valid[nmsk]=1;
												}
												for(j=0; j<4 && cpt1; j++)
												{
													cpt1=strchr(cpt1+1,',');
												}
											}
											if(valid[nmsk])
											{
												nmsk++;
											}
										}
									}
								}
							}
						}
						fclose(fh);
					}
				}
			}
			/* Without a channel id nothing was erased or loaded in this pass: keep
			   the masks on the screen where they are painted. A mode that changed
			   is taken up in a later pass. */
			if(!idok && omode>=0)
			{
				pmode=omode;
				pmode43=omode43;
			}
			if(mask)
			{
				if (debug)
					printf("[logomask] aspectratio = %d, pmode43 = %d\n", pmode, pmode43);
				if(access("/tmp/.logomask_pause",0)!=-1)
					continue;
				/* painted for other modes, as after a pause in which the mode changed */
				if(omode!=pmode || omode43!=pmode43)
					clear_masks();
				omode=pmode;
				omode43=pmode43;
				for(m=0; m<nmsk; m++)
				{
					if(valid[m])
					{
						xxw=xw[pmode43][m][pmode];
						if(xxw>0)
						{
							xxp=xp[pmode43][m][pmode];
							yyp=yp[pmode43][m][pmode];
							yyw=yw[pmode43][m][pmode];
							cmc.lpixel=mc[m].lpixel;
							RenderBox(xxp, yyp, xxp+xxw, yyp+yyw, (test)?GRID:FILL, &cmc);
							for(i=0;i<=yyw;i++)
							{
								j=(yyp+i)*fix_screeninfo.line_length+(xxp<<2);
								if((j+(xxw<<2))<=fix_screeninfo.line_length*var_screeninfo.yres)
								{
									memcpy(lfb+j, lbb+j, xxw<<2);
								}
							}
						}
						if (debug)
							printf("[logomask] mask%d: xxp=%d, xxw=%d, yyp=%d, yyw=%d\n",m+1,xxp,xxw,yyp,yyw);
					}
				}
			}
		}
	}

	clear_masks();

	printf("[logomask] Received signal %d, quitting\n", (int)quit);
	free(lbb);
	munmap(lfb, fix_screeninfo.smem_len);
	close(fb);
	/* the PID file is the daemon's: logomask in the foreground has written none */
	if(!foreground)
		unlink(PID_FILE);
	exit(0);
}

