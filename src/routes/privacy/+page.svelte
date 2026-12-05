<script>
	import { ParaglideMessage } from '@inlang/paraglide-js-svelte';
	import { m } from '#lib/paraglide/messages.js';

	const email = 'khismatullina1973@gmail.com';
	const complaintUrl =
		'https://www.datenschutz-berlin.de/buergerinnen-und-buerger/beschwerde/einreichen-einer-beschwerde';
</script>

<svelte:head>
	<title>{m.footer_privacy()} · Sweet Art</title>
</svelte:head>

<article class="layout-reading">
	<h2>{m.footer_privacy()}</h2>

	<section>
		<h3>{m.privacy_controller_heading()}</h3>

		<p>
			<ParaglideMessage message={m.privacy_controller_p1} inputs={{ email }}>
				{#snippet link({ children })}
					<a href={`mailto:${email}`}>{@render children?.()}</a>
				{/snippet}
			</ParaglideMessage>
		</p>
	</section>

	<section>
		<h2>{m.privacy_website_heading()}</h2>
		<p>{m.privacy_website_p1()}</p>
	</section>

	<section>
		<h2>{m.privacy_phone_heading()}</h2>
		<p>{m.privacy_phone_p1()}</p>
		<p>{m.privacy_phone_p2()}</p>
		<p>{m.privacy_phone_p3()}</p>
	</section>

	<section>
		<h2>{m.privacy_instagram_heading()}</h2>

		<p>
			<ParaglideMessage message={m.privacy_instagram_p1} inputs={{}}>
				{#snippet strong({ children })}
					<strong>{@render children?.()}</strong>
				{/snippet}
			</ParaglideMessage>
		</p>
	</section>

	<section>
		<h2>{m.privacy_rights_heading()}</h2>
		<p>{m.privacy_rights_p1()}</p>

		<p>
			<ParaglideMessage message={m.privacy_rights_p2} inputs={{}}>
				{#snippet strong({ children })}
					<strong>{@render children?.()}</strong>
				{/snippet}
			</ParaglideMessage>
		</p>

		<p>
			<ParaglideMessage message={m.privacy_rights_p3} inputs={{}}>
				{#snippet strong({ children })}
					<strong>{@render children?.()}</strong>
				{/snippet}

				{#snippet link({ children })}
					<a href={complaintUrl}>{@render children?.()}</a>
				{/snippet}
			</ParaglideMessage>
		</p>
	</section>
</article>
