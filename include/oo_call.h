#ifndef OO_CALL_H
#define OO_CALL_H

#include "amxxmodule.h"

#include <vector>
#include <deque>
#include <string>

namespace oo
{
	using AmxxForward = int;
	using ArgDataList = std::vector<long>;
	using ArgTypeList = std::vector<int>;
	using ObjectHash = size_t;

	struct Call
	{
		AMX *amx;
		cell result;
		cell state;
		ObjectHash _this;
		const ArgTypeList *list; 
		ArgDataList *data;
		std::vector<cell> *celldata;
		std::vector<std::string> *strdata;
		std::string name;
	};

	class CallStack
	{
	public:
		void Push(AMX *amx, ObjectHash _this, const ArgTypeList *list, ArgDataList *data, std::vector<cell> *celldata, std::vector<std::string> *strdata, const std::string &name);
		void Pop();
		Call* Get();
		Call* Front();
		void Clear();

		const std::deque<Call> &GetCalls() const { return m_calls; };

		static CallStack* Instance();

		CallStack(const CallStack&) = delete;
		CallStack& operator=(const CallStack&) = delete;

		CallStack() {}
	private:

		std::deque<Call> m_calls;
	};
}

#endif // OO_CALL_H