import { onBeforeUnmount, onMounted, ref } from 'vue'

export function usePortraitLayout(forcePortrait = true) {
  const isPortrait = ref(forcePortrait)

  function update() {
    if (forcePortrait) {
      isPortrait.value = true
      return
    }
    isPortrait.value = window.innerHeight >= window.innerWidth
  }

  onMounted(() => {
    update()
    if (!forcePortrait) {
      window.addEventListener('resize', update)
    }
  })

  onBeforeUnmount(() => {
    if (!forcePortrait) {
      window.removeEventListener('resize', update)
    }
  })

  return { isPortrait }
}
