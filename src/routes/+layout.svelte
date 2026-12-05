<script>
	import '../app.css';
	import { page } from '$app/state';
	import Header from '#lib/components/header/Header.svelte';
	import Footer from '#lib/components/footer/Footer.svelte';
	import { siteUrl, siteUrls } from '#lib/config/site.js';

	/** @type {{ children: import('svelte').Snippet }} */
	let { children } = $props();
</script>

<svelte:head>
	<link rel="canonical" href={new URL(page.url.pathname, siteUrl).href} />

	{#each Object.entries(siteUrls) as [locale, url]}
		<link rel="alternate" hreflang={locale} href={new URL(page.url.pathname, url).href} />
	{/each}

	<link rel="alternate" hreflang="x-default" href={new URL(page.url.pathname, siteUrls.de).href} />
</svelte:head>

<Header />

<main>
	{@render children()}
</main>

<Footer />
