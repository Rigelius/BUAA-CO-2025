import os
import time
import logging
from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import WebDriverWait

logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')

class BUAAScraper:
    def __init__(self, username, password, pie_id, headless=False):
        self.username = username
        self.password = password
        self.pie_id = pie_id
        self.base_url = f"http://cscore.buaa.edu.cn/#/problem?PieId={pie_id}"

        self.options = webdriver.ChromeOptions()
        if headless:
            self.options.add_argument('--headless')
            self.options.add_argument('--window-size=1920,1080')
        self.options.add_argument('--disable-blink-features=AutomationControlled')
        self.browser = webdriver.Chrome(options=self.options)

        self.save_dir = f"problems_screenshots_pie_{pie_id}"
        os.makedirs(self.save_dir, exist_ok=True)

    def close(self):
        self.browser.quit()

    def smart_click(self, selector, timeout=10):
        try:
            el = WebDriverWait(self.browser, timeout).until(
                EC.element_to_be_clickable((By.CSS_SELECTOR, selector))
            )
            el.click()
            return True
        except Exception:
            try:
                self.browser.execute_script(f'document.querySelector("{selector}").click();')
                return True
            except:
                return False

    def smart_fill(self, selector, text, timeout=10):
        try:
            el = WebDriverWait(self.browser, timeout).until(
                EC.element_to_be_clickable((By.CSS_SELECTOR, selector))
            )
            el.clear()
            el.send_keys(text)
        except Exception:
            try:
                self.browser.execute_script(f"document.querySelector('{selector}').value = '{text}';")
            except:
                pass

    def login(self):
        logging.info(f"打开页面 (PieId={self.pie_id})...")
        login_url = f"http://cscore.buaa.edu.cn/#/problem?ProblemId=1&PieId={self.pie_id}"
        self.browser.get(login_url)

        try:
            if self.smart_click(".v-btn__content .align-center", timeout=5):
                logging.info("点击登录按钮")
                WebDriverWait(self.browser, 10).until(
                    EC.presence_of_element_located((By.CSS_SELECTOR, "iframe#loginIframe"))
                )
                self.browser.switch_to.frame('loginIframe')
                self.smart_fill("div.content-con-box:nth-of-type(1) div.item:nth-of-type(1) input", self.username)
                time.sleep(0.5)
                self.smart_fill("div.content-con-box:nth-of-type(1) div.item:nth-of-type(3) input", self.password)
                time.sleep(0.5)
                self.smart_click("div.content-con-box:nth-of-type(1) div.item:nth-of-type(7) input")
                self.browser.switch_to.default_content()
                time.sleep(3)
                try:
                    self.smart_click(".v-btn__content .align-center", timeout=3)
                except:
                    pass
                logging.info("登录完成")
                return True
            else:
                return True
        except Exception as e:
            logging.error(f"登录出错: {e}")
            return False

    def scrape_problems(self, start_id, end_id):
        logging.info(f"开始抓取 PieId={self.pie_id}, 范围: {start_id}-{end_id}")

        for i in range(start_id, end_id + 1):
            url = f"http://cscore.buaa.edu.cn/#/problem?ProblemId={i}&PieId={self.pie_id}"
            self.browser.get(url)
            logging.info(f"ProblemId: {i}")

            try:
                WebDriverWait(self.browser, 10).until(
                    EC.presence_of_element_located((By.CSS_SELECTOR, ".v-card__text"))
                )
                loaded = False
                for _ in range(10):
                    text = self.browser.find_element(By.CSS_SELECTOR, ".v-card__text").text
                    if "加载中" not in text and text.strip():
                        loaded = True
                        break
                    time.sleep(0.5)

                if loaded:
                    filename = os.path.join(self.save_dir, f"Pie{self.pie_id}-Prob{i}.png")
                    self.browser.save_screenshot(filename)
                    logging.info(f"已保存: {filename}")
                else:
                    logging.warning(f"题目 {i} 加载超时")
            except Exception as e:
                logging.error(f"题目 {i} 异常: {e}")

            time.sleep(1.5)

if __name__ == "__main__":
    USERNAME = ""  # 填入你的用户名
    PASSWORD = ""  # 填入你的密码
    TARGET_PIE_ID = 1338
    START_ID = 426
    END_ID = 1060

    if not USERNAME or not PASSWORD:
        print("请先配置账号和密码！")
    else:
        scraper = BUAAScraper(USERNAME, PASSWORD, pie_id=TARGET_PIE_ID)
        try:
            if scraper.login():
                time.sleep(3)
                scraper.scrape_problems(START_ID, END_ID)
        finally:
            scraper.close()