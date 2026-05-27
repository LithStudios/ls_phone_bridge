const resourceName =
  typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'ls_phone_bridge'

export async function nuiCall(eventName, data = {}) {
  const response = await fetch(`https://${resourceName}/${eventName}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json; charset=UTF-8' },
    body: JSON.stringify(data),
  })
  return response.json()
}

export function onNuiMessage(handler) {
  const listener = (event) => {
    if (event?.data?.action) {
      handler(event.data)
    }
  }
  window.addEventListener('message', listener)
  return () => window.removeEventListener('message', listener)
}
