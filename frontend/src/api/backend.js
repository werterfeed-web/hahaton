function authHeaders(token) {
  const headers = { 'Content-Type': 'application/json' }
  if (token) {
    headers.Authorization = 'Token token=' + token
  }
  return headers
}

async function parseJson(res) {
  const text = await res.text()
  if (!text) return {}
  try {
    return JSON.parse(text)
  } catch (e) {
    return { raw: text }
  }
}

export async function apiLogin(login, password, role) {
  const res = await fetch('/api/session', {
    method: 'POST',
    headers: authHeaders(),
    body: JSON.stringify({ login, password, role })
  })
  const data = await parseJson(res)
  return { ok: res.ok, status: res.status, data }
}

export async function apiLogout(token) {
  await fetch('/api/session', {
    method: 'DELETE',
    headers: authHeaders(token)
  })
}

export async function apiBindDevice(token, publicKeyB64) {
  const res = await fetch('/api/device', {
    method: 'POST',
    headers: authHeaders(token),
    body: JSON.stringify({ public_key: publicKeyB64 })
  })
  const data = await parseJson(res)
  return { ok: res.ok, status: res.status, data }
}

export async function apiGetTeacherLessons(token) {
  const res = await fetch('/api/teacher/lessons', {
    headers: authHeaders(token)
  })
  const data = await parseJson(res)
  return { ok: res.ok, status: res.status, data }
}

export async function apiGetLessonMarks(token, lessonId) {
  const res = await fetch(
    `/api/teacher/lessons/${lessonId}/marks`,
    {
      headers: authHeaders(token)
    }
  )

  const data = await parseJson(res)

  return {
    ok: res.ok,
    status: res.status,
    data
  }
}

export async function apiGetLessonQr(token, lessonId) {
  const res = await fetch('/api/teacher/lessons/' + lessonId + '/qr', {
    headers: authHeaders(token)
  })
  const data = await parseJson(res)
  return { ok: res.ok, status: res.status, data }
}

export async function apiCreateMark(token, payload) {
  const res = await fetch('/api/marks', {
    method: 'POST',
    headers: authHeaders(token),
    body: JSON.stringify(payload)
  })
  const data = await parseJson(res)
  return { ok: res.ok, status: res.status, data }
}

export async function apiDemoClock() {
  const res = await fetch('/api/demo/clock')
  const data = await parseJson(res)
  return { ok: res.ok, status: res.status, data }
}

export async function apiDemoAdvance(minutes) {
  const res = await fetch('/api/demo/advance', {
    method: 'POST',
    headers: authHeaders(),
    body: JSON.stringify({ minutes })
  })
  const data = await parseJson(res)
  return { ok: res.ok, status: res.status, data }
}

export async function apiDemoReset() {
  const res = await fetch('/api/demo/reset', {
    method: 'POST',
    headers: authHeaders()
  })
  const data = await parseJson(res)
  return { ok: res.ok, status: res.status, data }
}

export const reasonLabels = {
  bad_format: 'Неверный формат QR-кода',
  bad_signature: 'Подпись QR-кода не прошла проверку',
  expired: 'QR-код устарел (прошло больше 10 секунд)',
  lesson_not_active: 'Занятие сейчас не идёт',
  no_active_checkpoint: 'Окно отметки сейчас закрыто',
  wrong_group: 'Вы не состоите в группе этого занятия',
  device_required: 'Устройство не привязано',
  unknown_device: 'Устройство не найдено или неактивно',
  device_mismatch: 'Устройство привязано к другому студенту',
  bad_device_signature: 'Ошибка подписи устройства'
}
