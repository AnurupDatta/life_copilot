# e:\life_copilot\backend\brain\agents.py
from langchain_groq import ChatGroq
from langchain_core.prompts import ChatPromptTemplate, MessagesPlaceholder
from dotenv import load_dotenv
from langchain_core.messages import AIMessage, BaseMessage
from typing import List

from ..action_layer.tools import available_tools
from ..memory_system.long_term_memory import search_memories, add_memory
load_dotenv()

class PlannerAgent:
    def __init__(self):
        self.llm = ChatGroq(model="llama-3.1-8b-instant", temperature=0)
        
        # --- FIX: This line was missing. Add it back. ---
        self.llm_with_tools = self.llm.bind_tools(available_tools)
        
        self.prompt = ChatPromptTemplate.from_messages(
            [
                ("system", "You are a pragmatic planning agent. Your job is to determine if a tool is needed to answer the user's request. "
                 "First, review the user's request and the long-term memories. "
                 "If the request can be answered from memory, just respond with the answer. "
                 "If the request requires a tool (like searching the web, creating a reminder, or accessing a file), call the appropriate tool with the correct arguments. "
                 "If the request involves scheduling an event or appointment, use the 'schedule_event' tool. "
                 "If the request involves reading emails, use the 'read_recent_emails' tool."
                 "If the request involves sending an email, use the 'send_email' tool. "
                 "If the request involves searching your emails, use the 'search_emails' tool. "
                 "If the request involves summarizing unread emails, use the 'summarize_unread_emails' tool. "
                 "If the request involves adding task, use the 'add_task' tool"
                 "If the request involves listing tasks, use the 'list_tasks' tool."
                 "If the request involves scheduling a script or automation, use the 'schedule_script_tool'"
                 "If no tool is needed and the answer is not in memory, just acknowledge the user's message."),
                MessagesPlaceholder(variable_name="messages"),
                ("system", "Relevant Memories:\n<MEMORIES>\n{relevant_memories}\n</MEMORIES>"),
            ]
        )
        # This line will now work correctly
        self.chain = self.prompt | self.llm_with_tools


    def run(self, messages: List[BaseMessage]) -> AIMessage:
        print("PlannerAgent: Searching long-term memory...")
        user_query = messages[-1].content
        
        relevant_memories_list = search_memories(user_query)
        
        memories_str = "\n".join(
            f"- {mem['content']} (recorded at: {mem['metadata'].get('created_at', 'N/A')})" 
            for mem in relevant_memories_list
        ) if relevant_memories_list else "No relevant memories found."
        
        print(f"PlannerAgent: Found relevant memories:\n{memories_str}")
        print("PlannerAgent: Analyzing conversation to generate a plan/tool call...")
        
        # The result of this call will now have .tool_calls if a tool is needed
        result = self.chain.invoke({
            "messages": messages,
            "relevant_memories": memories_str
        })
        
        if result.tool_calls:
            print(f"PlannerAgent: Generated tool calls -> {result.tool_calls}")
        else:
            print(f"PlannerAgent: No tool call generated. Responding directly.")
            
        return result

# ... The other agents (Executor, Responder, MemorySaver) are unchanged ...
# class ExecutorAgent:
#     def __init__(self):
#         self.llm = ChatGroq(model="llama-3.1-8b-instant", temperature=0)
#         self.llm_with_tools = self.llm.bind_tools(available_tools)
        
#         # --- *** RADICAL SIMPLIFICATION - REMOVE THE PROMPT *** ---
#         # We will rely solely on the explicit plan from the Planner and the
#         # power of the bind_tools function. The Planner's output is now
#         # so good that the Executor needs no system prompt of its own.
#         self.prompt = ChatPromptTemplate.from_messages(
#             [
#                 MessagesPlaceholder(variable_name="messages"),
#             ]
#         )
#         self.chain = self.prompt | self.llm_with_tools

#     def run(self, messages: List[BaseMessage]) -> AIMessage:
#         print("ExecutorAgent: Analyzing conversation to find a tool or respond...")
        
#         # --- Pass only the last message (the plan) to the LLM ---
#         plan_message = [messages[-1]]
        
#         ai_message = self.chain.invoke({"messages": plan_message})
        
#         if not hasattr(ai_message, 'tool_calls') or not ai_message.tool_calls:
#             print("ExecutorAgent: No tool call was deemed necessary. Responding to user.")
#         else:
#             print(f"ExecutorAgent: Found tool calls: {ai_message.tool_calls}")
        
#         return ai_message
    
class ResponderAgent:
    def __init__(self):
        self.llm = ChatGroq(model="llama-3.1-8b-instant", temperature=0)
        # --- *** FINAL, STRICT RESPONDER PROMPT *** ---
        self.prompt = ChatPromptTemplate.from_messages(
            [
                ("system", "You are a helpful assistant. Your job is to turn the last message in the conversation history into a clear, friendly response for the user. "
                 "If the last message contains a list, summarize or present it clearly. "
                 "If it is a tool output, rephrase it conversationally. "
                 "If it is a confirmation, acknowledge it. "
                 "Always base your response ONLY on the last message. Do not ask for more information or say you cannot see the last message."),
                MessagesPlaceholder(variable_name="messages"),
            ]
        )
        self.chain = self.prompt | self.llm

    def run(self, messages: List[BaseMessage]) -> AIMessage:
        print("ResponderAgent: Formulating final response based on the last message...")
        print(f"ResponderAgent: Last message type: {type(messages[-1])}, content: {messages[-1].content}")
        last_message_only = [messages[-1]]
        return self.chain.invoke({"messages": last_message_only})

    
class MemorySaverAgent:
    def __init__(self):
        self.llm = ChatGroq(model="llama-3.1-8b-instant", temperature=0)
        self.prompt = ChatPromptTemplate.from_messages(
            [
                ("system", "You are a memory analyst agent. Your sole job is to look at the user's message and extract a core fact about them if one exists. "
                 "Core facts include user preferences (e.g., 'the user's favorite color is blue'), personal details (e.g., 'the user lives in Paris'), or explicit instructions.\n"
                 "If the user's message contains a core fact, rephrase it as a simple, clear statement from a third-person perspective. For example, if the user says 'I love the color purple', you should output 'The user's favorite color is purple.'\n"
                 "If the user's message does NOT contain any new core information (e.g., it's a simple question like 'what time is it?' or a greeting), you MUST respond with only the string 'NO_MEMORY' and nothing else."),
                MessagesPlaceholder(variable_name="messages"),
            ]
        )
        self.chain = self.prompt | self.llm

    def run(self, messages: List[BaseMessage]):
        print("MemorySaverAgent: Analyzing user message for memorable facts...")
        user_message_only = [messages[0]]
        memory_to_save = self.chain.invoke({"messages": user_message_only}).content
        
        if memory_to_save and "NO_MEMORY" not in memory_to_save:
            add_memory(memory_to_save)
            print(f"MemorySaverAgent: Saved memory -> '{memory_to_save}'")
        else:
            print("MemorySaverAgent: No new memory to save.")
        
        return None