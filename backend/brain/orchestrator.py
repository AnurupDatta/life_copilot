# e:\life_copilot\backend\brain\orchestrator.py
from langchain_groq import ChatGroq
from langgraph.graph import StateGraph, END
from typing import TypedDict, List, Annotated
from langchain_core.messages import BaseMessage, AIMessage, ToolMessage
import operator

# Import agents and tools
from .agents import PlannerAgent, ResponderAgent, MemorySaverAgent
from ..action_layer.tools import execute_tool

# --- State Definition ---
class AgentState(TypedDict):
    messages: Annotated[List[BaseMessage], operator.add]
    final_response: str

# --- Define Agent Nodes ---
def run_planner(state: AgentState):
    planner = PlannerAgent()
    plan_result = planner.run(state['messages'])
    return {"messages": state['messages'] + [plan_result]}

def run_responder(state: AgentState):
    responder = ResponderAgent()
    response = responder.run(state['messages'])
    # Append the responder's output to the conversation history
    return {"messages": state["messages"] + [response], "final_response": response.content}

def run_memory_saver(state: AgentState):
    memory_saver = MemorySaverAgent()
    initial_user_message = state['messages'][0]
    final_ai_response = state['messages'][-1]
    memory_saver.run([initial_user_message, final_ai_response])
    return None

# --- SIMPLIFIED CONDITIONAL LOGIC AND TOOL EXECUTION ---

def should_execute_tools(state: AgentState) -> str:
    """
    Checks if the planner's output contains a tool call.
    """
    print("Orchestrator: Checking for tool calls...")
    last_message = state['messages'][-1]
    if hasattr(last_message, "tool_calls") and last_message.tool_calls:
        print("Orchestrator: Tool calls found.")
        return "execute_tools"
    print("Orchestrator: No tool calls, proceeding to responder.")
    return "responder"

def execute_tools(state: AgentState) -> dict:
    print("Orchestrator: Executing tools...")
    ai_message = state["messages"][-1]
    tool_messages = []
    for tool_call in ai_message.tool_calls:
        output = execute_tool(tool_call)
        tool_messages.append(ToolMessage(content=str(output), tool_call_id=tool_call["id"]))
    
    print(f"Orchestrator: Tool execution results -> {tool_messages}")
    # Make sure to append tool_messages to the conversation history
    return {"messages": state["messages"] + tool_messages}

# --- Build the Graph ---
def get_graph():
    workflow = StateGraph(AgentState)

    workflow.add_node("planner", run_planner)
    workflow.add_node("execute_tools", execute_tools)
    workflow.add_node("responder", run_responder)
    workflow.add_node("memory_saver", run_memory_saver)

    workflow.set_entry_point("planner")

    workflow.add_conditional_edges(
        "planner",
        should_execute_tools,
        {
            "execute_tools": "execute_tools",
            "responder": "responder",
        },
    )
    
    workflow.add_edge("execute_tools", "responder")
    workflow.add_edge("responder", "memory_saver")
    workflow.add_edge("memory_saver", END)

    return workflow.compile()

# --- Main Application ---
app = get_graph()