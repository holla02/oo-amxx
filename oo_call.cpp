#include "oo_call.h"
#include "oo_defs.h"

namespace oo
{
	void CallStack::Push(AMX *amx, ObjectHash _this, const ArgTypeList *list, ArgDataList *data, std::vector<cell> *celldata, std::vector<std::string> *strdata, const std::string &name)
	{
		m_calls.emplace_back(Call{amx, 0, OO_CONTINUE, _this, list, data, celldata, strdata, name});
	}

	void CallStack::Pop()
	{
		m_calls.pop_back();
	}

	Call* CallStack::Get()
	{
		return &m_calls.back();
	}

	Call* CallStack::Front()
	{
		return &m_calls.front();
	}

	void CallStack::Clear()
	{
		m_calls.clear();
	}

	CallStack* CallStack::Instance()
	{
		static CallStack cs;
		return &cs;
	}
}