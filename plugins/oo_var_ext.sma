#include <amxmodx>
#include <oo>

//#define DEBUG

#if defined DEBUG
	#define __debug(%0) log_amx(%0)
#else
	#define __debug(%0)
#endif

enum ResourceType
{
	RT_Array,
	RT_Trie,
	RT_Object,
};

enum _:OOResource_e
{
	ResourceType:OOR_Type,
	OOR_Name[32],
	OOR_ArrSize,
};

new Trie:g_ooResources;

public plugin_init()
{
	register_plugin("OO Variable Extension", OO_VERSION_STR, "holla");
}

public plugin_natives()
{
	register_native("oo_var_array", "native_var_array");
	register_native("oo_var_trie", "native_var_trie");
	register_native("oo_var_object", "native_var_object");

	g_ooResources = TrieCreate();
}

public native_var_array()
{
	static class[32], name[32];
	get_string(1, class, charsmax(class));
	get_string(2, name, charsmax(name));

	new size = get_param(3);
	oo_var(class, name, size);

	new arr_size = get_param(4);
	RegisterOOResource(RT_Array, class, name, arr_size);
}

public native_var_trie()
{
	static class[32], name[32];
	get_string(1, class, charsmax(class));
	get_string(2, name, charsmax(name));

	new size = get_param(3);
	oo_var(class, name, size);

	RegisterOOResource(RT_Trie, class, name);
}

public native_var_object()
{
	static class[32], name[32];
	get_string(1, class, charsmax(class));
	get_string(2, name, charsmax(name));

	new size = get_param(3);
	oo_var(class, name, size);

	RegisterOOResource(RT_Object, class, name);
}

public oo_on_ctor(const class[], num_args, any:this)
{
	__debug("--- oo_on_ctor(%s) start ---", class)

	static Array:resources;
	if (TrieGetCell(g_ooResources, class, resources))
	{
		static data[OOResource_e], varsize;
		for (new i = ArraySize(resources)-1, j; i >= 0; i--)
		{
			ArrayGetArray(resources, i, data);

			switch (data[OOR_Type])
			{
				case RT_Array:
				{
					varsize = oo_get_var_size(this, data[OOR_Name]);
					for (j = 0; j < varsize; j++)
					{
						static Array:arr;
						oo_set(this, data[OOR_Name], @range(j..j+1, ArrayCreate(data[OOR_ArrSize])[0..1]));
						oo_get(this, data[OOR_Name], @range(j..j+1, arr[0..1]))
						__debug("%s@%s ARRAY (%d) created", class, data[OOR_Name], arr)
					}
				}
				case RT_Trie:
				{
					varsize = oo_get_var_size(this, data[OOR_Name]);
					for (j = 0; j < varsize; j++)
					{
						static Trie:tri;
						oo_set(this, data[OOR_Name], @range(j..j+1, TrieCreate()[0..1]));
						oo_get(this, data[OOR_Name], @range(j..j+1, tri[0..1]))
						__debug("%s@%s TRIE (%d) created", class, data[OOR_Name], tri)
					}
				}
			}
		}
	}

	__debug("--- oo_on_ctor(%s) end ---^n", class)
}

public oo_on_dtor(const class[], any:this)
{
	__debug("--- oo_on_dtor(%s) start ---", class)

	static Array:resources;
	if (TrieGetCell(g_ooResources, class, resources))
	{
		static data[OOResource_e], varsize;
		for (new i = ArraySize(resources)-1, j; i >= 0; i--)
		{
			ArrayGetArray(resources, i, data);

			switch (data[OOR_Type])
			{
				case RT_Array:
				{
					varsize = oo_get_var_size(this, data[OOR_Name]);
					for (j = 0; j < varsize; j++)
					{
						static Array:arr;
						oo_get(this, data[OOR_Name], @range(j..j+1, arr[0..1]))
						if (arr != Invalid_Array)
						{
							__debug("%s@%s ARRAY (%d) deleted", class, data[OOR_Name], arr)
							ArrayDestroy(arr);
						}
					}
				}
				case RT_Trie:
				{
					varsize = oo_get_var_size(this, data[OOR_Name]);
					for (j = 0; j < varsize; j++)
					{
						static Trie:tri;
						oo_get(this, data[OOR_Name], @range(j..j+1, tri[0..1]))
						if (tri != Invalid_Trie)
						{
							__debug("%s@%s TRIE (%d) deleted", class, data[OOR_Name], tri)
							TrieDestroy(tri);
						}
					}
				}
				case RT_Object:
				{
					varsize = oo_get_var_size(this, data[OOR_Name]);
					for (j = 0; j < varsize; j++)
					{
						static Object:obj;
						oo_get(this, data[OOR_Name], @range(j..j+1, obj[0..1]))
						if (oo_object_exists(obj))
						{
							__debug("%s@%s OBJECT (%d) deleted", class, data[OOR_Name], obj)
							oo_delete(obj);
						}
					}
				}
			}
		}
	}

	__debug("--- oo_on_dtor(%s) end ---^n", class)
}

RegisterOOResource(ResourceType:type, const class[], const name[], size=0)
{
	new Array:resources;
	if (!TrieGetCell(g_ooResources, class, resources))
	{
		resources = ArrayCreate(OOResource_e);
		TrieSetCell(g_ooResources, class, resources);
	}

	static data[OOResource_e];
	data[OOR_Type] = type;
	data[OOR_ArrSize] = size;
	copy(data[OOR_Name], charsmax(data[OOR_Name]), name);

	ArrayPushArray(resources, data);
}