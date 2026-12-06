<template>
  <footer class="footer">
    <div class="footer-box">
      <div class="f-report">
        <router-link to="/services/support" class="support-link">
          <svg xmlns="http://www.w3.org/2000/svg" width="21" height="21" fill="none" viewBox="0 0 21 19">
            <path fill="currentColor" d="M18.11 2.853C16.142.98 13.467.111 10.747.445 6.922.914 3.716 3.901 2.942 7.691c-.42 2.163-.133 4.281.884 6.199L.554 16.275a1.382 1.382 0 0 0-.487 1.539c.177.557.708.936 1.305.936h10.215c5.02 0 9.133-3.813 9.398-8.695.155-2.72-.884-5.351-2.875-7.202Zm-6.523 14.225H2.278l2.654-1.94c.619-.446.796-1.293.42-1.984-.863-1.56-1.128-3.345-.752-5.15.597-3.1 3.228-5.53 6.346-5.909a7.493 7.493 0 0 1 6.037 1.962 7.491 7.491 0 0 1 2.344 5.909c-.2 3.99-3.605 7.112-7.74 7.112Z" />
            <path fill="currentColor" d="M11.897 11.126c.619 0 1.105-.513 1.105-1.115V5.374c0-.624-.508-1.115-1.105-1.115-.62 0-1.106.513-1.106 1.115v4.637a1.1 1.1 0 0 0 1.106 1.115ZM13.246 13.511c0 .751-.604 1.36-1.348 1.36a1.355 1.355 0 0 1-1.35-1.36c0-.751.605-1.36 1.35-1.36.745 0 1.348.609 1.348 1.36Z" />
          </svg>
          <span class="f-text">Обратиться в службу поддержки</span>
        </router-link>
      </div>

      <div class="f-address">
        <p class="f-text addr">445020, Самарская область,
 Тольятти, Белорусская ул., 14</p>
      </div>

      <div class="f-contact">
        <p class="f-text">+7 (8482) 63-00-44</p>
        <a href="mailto:student@tltsu.ru" class="f-text mail">student@tltsu.ru</a>
      </div>
    </div>
  </footer>
</template>

<style scoped>
.footer {
  width: 100%;
  background: #081B47;
  padding: 24px 0;
  color: #FFFFFF;
}

.footer-box {
  width: 100%;
  max-width: 1536px;
  margin: 0 auto;
  padding: 0 24px;
  display: grid;
  grid-template-columns: repeat(5, 1fr);
  grid-template-areas: 'report . . address contact';
  align-items: start;
}

.f-report {
  grid-area: report;
}

.f-address {
  grid-area: address;
}

.f-contact {
  grid-area: contact;
  display: flex;
  flex-direction: column;
  align-items: flex-start;
}

.support-link {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  color: #FFFFFF;
}

.support-link:hover {
  opacity: 0.85;
}

.f-text {
  margin: 0;
  font-weight: 350;
  font-size: 14px;
  line-height: 1.42;
  color: #FFFFFF;
}

.addr {
  white-space: pre-line;
}

.mail {
  text-decoration: underline;
}

@media (max-width: 1199px) {
  .f-text {
    font-size: 12px;
  }
}

@media (max-width: 599px) {
  .footer-box {
    padding: 0 16px;
    grid-template-columns: 1fr;
    grid-template-areas:
      'address'
      'contact'
      'report';
    gap: 16px;
  }
}
</style>
