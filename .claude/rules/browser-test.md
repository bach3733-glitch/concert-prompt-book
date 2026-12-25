# Playwright로 화면을 확인할 때

Playwright의 동작(`click`, `fill` 등)은 대상이 보이지 않으면 기본 30초를 기다린다. 뒤에 `.catch(() => {})`를 붙이면 오류 없이 30초만 사라진다.

- 페이지를 만든 직후 `page.setDefaultTimeout(3000)`을 넣는다. 네트워크로 여는 `goto`에는 `{ timeout: 15000 }`을 따로 준다.
- 없거나 숨어 있을 수 있는 요소는 `if (await page.isVisible(선택자))`로 먼저 확인한다.
- 오류를 `.catch(() => {})`로 삼키지 않는다. 무시해도 되는 오류라면 내용을 출력한다.
- 휴대폰 폭에서는 메뉴 안의 요소가 숨어 있다. 메뉴를 먼저 연 뒤 조작한다.
- 고정 시간 대기(`waitForTimeout`)보다 `waitForSelector`, `waitForFunction`처럼 조건을 기다리는 방법을 쓴다.
