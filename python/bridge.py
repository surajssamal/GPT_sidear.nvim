#!/usr/bin/env python3
"""
GPT Sidebar Bridge - Automates browser interaction with free GPT services
Uses Playwright for browser automation
"""

import sys
import json
import asyncio
import logging
from typing import Optional, Dict, Any

# Try to import playwright
try:
    from playwright.async_api import async_playwright, Browser, Page, TimeoutError as PlaywrightTimeout
except ImportError:
    print(json.dumps({
        "event": "error",
        "message": "Playwright not installed. Run: pip install playwright && playwright install"
    }), flush=True)
    sys.exit(1)

# Configure logging to stderr
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    stream=sys.stderr
)

class GPTBridge:
    def __init__(self):
        self.browser: Optional[Browser] = None
        self.page: Optional[Page] = None
        self.playwright = None
        self.current_url = None
        
    async def init_browser(self, url: str) -> Dict[str, Any]:
        """Initialize browser and navigate to GPT service"""
        try:
            if not self.playwright:
                self.playwright = await async_playwright().start()
            
            if not self.browser:
                # Launch browser in non-headless mode so user can see it
                self.browser = await self.playwright.chromium.launch(
                    headless=False,
                    args=['--disable-blink-features=AutomationControlled']
                )
            
            if not self.page:
                self.page = await self.browser.new_page()
            
            self.current_url = url
            await self.page.goto(url, wait_until='networkidle', timeout=30000)
            
            # Wait for page to be interactive
            await self.page.wait_for_load_state('domcontentloaded')
            
            logging.info(f"Browser initialized at {url}")
            return {"success": True, "url": url}
            
        except Exception as e:
            logging.error(f"Failed to initialize browser: {e}")
            return {"success": False, "error": str(e)}
    
    async def send_message(self, message: str) -> Dict[str, Any]:
        """Send message to GPT and get response"""
        if not self.page:
            return {"error": "Browser not initialized"}
        
        try:
            # This is a generic implementation for HuggingChat
            # Wait for the input field (adjust selector based on the site)
            selectors = [
                'textarea[placeholder*="Ask anything"]',
                'textarea[name="message"]',
                'textarea[placeholder*="Type"]',
                'textarea[placeholder*="message"]',
                'div[contenteditable="true"]',
                'input[type="text"]'
            ]
            
            input_element = None
            for selector in selectors:
                try:
                    input_element = await self.page.wait_for_selector(
                        selector, 
                        timeout=5000,
                        state='visible'
                    )
                    if input_element:
                        logging.info(f"Found input with selector: {selector}")
                        break
                except PlaywrightTimeout:
                    continue
            
            if not input_element:
                # Take screenshot for debugging
                await self.page.screenshot(path='/tmp/gpt-sidebar-debug.png')
                return {"error": "Could not find input field. Screenshot saved to /tmp/gpt-sidebar-debug.png"}
            
            # Clear existing text
            await input_element.click()
            await self.page.keyboard.press('Control+A')
            await self.page.keyboard.press('Backspace')
            
            # Type the message
            await input_element.type(message, delay=50)
            
            # Find and click send button
            send_selectors = [
                'button[type="submit"]',
                'button:has-text("Send")',
                'button[aria-label*="Send"]',
                'button[aria-label*="Submit"]',
            ]
            
            send_button = None
            for selector in send_selectors:
                try:
                    send_button = await self.page.wait_for_selector(
                        selector,
                        timeout=2000,
                        state='visible'
                    )
                    if send_button:
                        break
                except PlaywrightTimeout:
                    continue
            
            if send_button:
                await send_button.click()
            else:
                # Try pressing Enter
                await self.page.keyboard.press('Enter')
            
            # Wait for response
            await asyncio.sleep(2)  # Initial wait for response to start
            
            # Look for response elements
            response_selectors = [
                'div.prose',  # Common for HuggingChat
                'div[class*="message"]',
                'div[class*="response"]',
                'div[class*="assistant"]',
                'pre',
                'code',
            ]
            
            # Wait for new content
            max_wait = 30
            last_content = ""
            stable_count = 0
            
            for _ in range(max_wait):
                await asyncio.sleep(1)
                
                # Try to get response text
                current_content = ""
                for selector in response_selectors:
                    try:
                        elements = await self.page.query_selector_all(selector)
                        if elements:
                            # Get last element (most recent response)
                            last_element = elements[-1]
                            text = await last_element.inner_text()
                            if len(text) > len(current_content):
                                current_content = text
                    except:
                        pass
                
                # Check if content is stable
                if current_content == last_content and current_content:
                    stable_count += 1
                    if stable_count >= 3:  # Stable for 3 seconds
                        break
                else:
                    stable_count = 0
                    last_content = current_content
            
            if current_content:
                return {"response": current_content.strip()}
            else:
                # Fallback: get all visible text
                body_text = await self.page.inner_text('body')
                return {"response": "Response received but could not extract. Check browser window."}
                
        except Exception as e:
            logging.error(f"Error sending message: {e}")
            return {"error": str(e)}
    
    async def new_chat(self) -> Dict[str, Any]:
        """Start a new chat session"""
        try:
            if self.current_url:
                await self.page.goto(self.current_url, wait_until='networkidle')
                await asyncio.sleep(1)
                return {"success": True}
            else:
                return {"error": "No URL configured"}
        except Exception as e:
            return {"error": str(e)}
    
    async def close(self):
        """Clean up resources"""
        if self.browser:
            await self.browser.close()
        if self.playwright:
            await self.playwright.stop()

async def handle_command(bridge: GPTBridge, command: Dict[str, Any]) -> Dict[str, Any]:
    """Handle a command from Neovim"""
    cmd = command.get("command")
    params = command.get("params", {})
    cmd_id = command.get("id")
    
    result = {"id": cmd_id}
    
    try:
        if cmd == "init_browser":
            res = await bridge.init_browser(params.get("url"))
            result["result"] = res
        elif cmd == "send_message":
            res = await bridge.send_message(params.get("message"))
            result["result"] = res
        elif cmd == "new_chat":
            res = await bridge.new_chat()
            result["result"] = res
        else:
            result["error"] = f"Unknown command: {cmd}"
    except Exception as e:
        result["error"] = str(e)
        logging.error(f"Command error: {e}")
    
    return result

async def main():
    """Main event loop"""
    bridge = GPTBridge()
    
    # Send ready event
    print(json.dumps({"event": "ready"}), flush=True)
    
    try:
        # Read commands from stdin
        loop = asyncio.get_event_loop()
        reader = asyncio.StreamReader()
        protocol = asyncio.StreamReaderProtocol(reader)
        await loop.connect_read_pipe(lambda: protocol, sys.stdin)
        
        while True:
            try:
                line = await reader.readline()
                if not line:
                    break
                
                line = line.decode('utf-8').strip()
                if not line:
                    continue
                
                command = json.loads(line)
                result = await handle_command(bridge, command)
                print(json.dumps(result), flush=True)
                
            except json.JSONDecodeError as e:
                logging.error(f"JSON decode error: {e}")
            except Exception as e:
                logging.error(f"Error processing command: {e}")
                
    except KeyboardInterrupt:
        pass
    finally:
        await bridge.close()

if __name__ == "__main__":
    asyncio.run(main())
