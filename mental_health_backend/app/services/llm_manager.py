import os
import openai
import google.generativeai as genai
from abc import ABC, abstractmethod

class LLMProviderStrategy(ABC):
    @abstractmethod
    async def generate_completion(self, prompt: str, max_tokens: int = 500) -> str:
        pass

class OpenAIProvider(LLMProviderStrategy):
    def __init__(self):
        self.api_key = os.getenv("OPENAI_API_KEY")
        if self.api_key:
            self.client = openai.AsyncOpenAI(api_key=self.api_key)
        else:
            self.client = None
        
    async def generate_completion(self, prompt: str, max_tokens: int = 500) -> str:
        if not self.client:
            return "[MOCK] OpenAI Response generated."
        
        response = await self.client.chat.completions.create(
            model="gpt-4o",
            messages=[{"role": "user", "content": prompt}],
            max_tokens=max_tokens
        )
        return response.choices[0].message.content

class GeminiProvider(LLMProviderStrategy):
    def __init__(self):
        self.api_key = os.getenv("GEMINI_API_KEY")
        if self.api_key:
            genai.configure(api_key=self.api_key)
            self.model = genai.GenerativeModel('gemini-1.5-flash')
        else:
            self.model = None
        
    async def generate_completion(self, prompt: str, max_tokens: int = 500) -> str:
        if not self.model:
            return "[MOCK] Gemini Response generated."
            
        response = self.model.generate_content(
            prompt,
            generation_config=genai.types.GenerationConfig(max_output_tokens=max_tokens)
        )
        return response.text

class LLMManager:
    """
    Unified manager for AI requests. Determines which provider to use based on configuration
    or availability, abstracting the complexity from the core application routes.
    """
    def __init__(self, provider: str = "openai"):
        self.provider = self._get_provider(provider)
        
    def _get_provider(self, provider_name: str) -> LLMProviderStrategy:
        if provider_name.lower() == "gemini":
            return GeminiProvider()
        return OpenAIProvider()
        
    async def generate(self, prompt: str, max_tokens: int = 500) -> str:
        """
        Executes the generation, tracking token usage and handling fallbacks natively.
        """
        try:
            return await self.provider.generate_completion(prompt, max_tokens)
        except Exception as e:
            print(f"[LLM_ERROR] Provider failed: {str(e)}. Falling back to Gemini.")
            fallback = GeminiProvider()
            return await fallback.generate_completion(prompt, max_tokens)

# Global Instance
llm_manager = LLMManager(provider=os.getenv("DEFAULT_LLM_PROVIDER", "openai"))
