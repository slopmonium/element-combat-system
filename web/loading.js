// What the page shows until the game can draw. src/ui/loading_screen.gd goes on from here
// with the same title, bar and sky, so change both together, and loading.css with them.
(() => {
	const DOWNLOADED = 0.4; // where the bar stands after the download, as a share of everything
	const STARTED = 0.6; // and how far it may get while the engine starts
	const STARTING_MS = 4000;
	let share = 0;
	let startedAt = 0;

	// The game asks this when it takes over.
	window.loadingShare = () => {
		const passed = startedAt ? Math.min((performance.now() - startedAt) / STARTING_MS, 1) : 0;
		return share + (STARTED - DOWNLOADED) * passed;
	};

	addEventListener('DOMContentLoaded', () => {
		const screen = document.createElement('div');
		screen.id = 'loading';
		screen.innerHTML = '<h1>Element Combat System</h1><div class="bar"><div class="gold"></div></div><p>Downloading</p>';
		document.getElementById('status').prepend(screen);
		const gold = screen.querySelector('.gold');
		const place = (at) => { gold.style.transform = `translateX(${(at - 1) * 100}%)`; };
		place(0);

		// Godot's page writes the download's progress into its own bar, which stays hidden.
		const progress = document.getElementById('status-progress');
		new MutationObserver(() => {
			if (startedAt || !progress.max || !progress.hasAttribute('value')) {
				return;
			}
			share = DOWNLOADED * progress.value / progress.max;
			place(share);
			if (progress.value >= progress.max) {
				// The page stands still while the engine starts. Browsers go on with an
				// animation like this one regardless.
				startedAt = performance.now();
				screen.querySelector('p').textContent = 'Waking the court';
				gold.style.transition = `transform ${STARTING_MS}ms linear`;
				place(STARTED);
			}
		}).observe(progress, { attributes: true });
	});
})();
