/* Insertion sort from support/benchmarks/stdcbench/c90base-isort.c
 * (Philipp Klaus Krause). cvu_get_sprite_y, cvu_set_sprite_y and
 * spm_sort are that benchmark. kernel() is the harness adapter: the
 * const position tables would fold, so the 20 sprites are loaded from
 * the runtime buffer and the inner update runs n times instead of 100.
 * The % 20 and % 8 tests stay in the source. */

typedef unsigned char uint_fast8_t;

struct cvu_sprite
{
	unsigned char y;
	unsigned char x;
	unsigned char name;
	unsigned char tag;
};

static int cvu_get_sprite_y(const struct cvu_sprite *sprite)
{
	if(sprite->y > 255 - 32)
		return((int)(sprite->y) - 256);
	return(sprite->y);
}

static void cvu_set_sprite_y(struct cvu_sprite *sprite, int y)
{
	if(y > 207)
		y = 207;
	if(y < -32)
		y = -32;
	if(y < 0)
		y += 256;

	sprite->y = y;
}

typedef unsigned char spm_sprite;
#define SPM_MAX_SPRITES 20
#define spm_get_sprite(i) (spm_sprites + (i))

struct cvu_sprite spm_sprites[SPM_MAX_SPRITES];
spm_sprite spm_sprites_list[SPM_MAX_SPRITES];

static void spm_sort(void)
{
	uint_fast8_t i, j;
	spm_sprite temp;
	int y;

	for(i = 1; i < SPM_MAX_SPRITES; i++)
	{
		j = i;
		temp = spm_sprites_list[j];
		y = cvu_get_sprite_y(spm_get_sprite(temp));
		while(j && y < cvu_get_sprite_y(spm_get_sprite(spm_sprites_list[j - 1])))
		{
			spm_sprites_list[j] = spm_sprites_list[j - 1];
			j--;
		}
		spm_sprites_list[j] = temp;
	}
}

void kernel(unsigned char *dst, unsigned char *src, unsigned int n)
{
	unsigned int i;
	volatile unsigned char *out;

	for(i = 0; i < SPM_MAX_SPRITES; i++)
	{
		spm_sprites[i].y = src[i * 4];
		spm_sprites[i].x = src[i * 4 + 1];
		spm_sprites[i].name = src[i * 4 + 2];
		spm_sprites[i].tag = src[i * 4 + 3];
		spm_sprites_list[i] = (spm_sprite)i;
	}

	for(i = 0; i < n; i++)
	{
		int y = cvu_get_sprite_y(spm_sprites + i % SPM_MAX_SPRITES);

		if (!(i % 8))
			y += 30;

		y++;

		cvu_set_sprite_y(spm_sprites + i % SPM_MAX_SPRITES, y);

		spm_sort();
	}

	out = dst;
	for(i = 0; i < SPM_MAX_SPRITES; i++)
		out[i] = spm_sprites_list[i];
	for(i = 0; i < SPM_MAX_SPRITES; i++)
		out[SPM_MAX_SPRITES + i] = spm_sprites[i].y;
}
