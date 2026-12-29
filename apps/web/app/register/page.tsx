"use client";

export default function Register() {
  return (
    <main className="authPage">
      <a className="authBrand" href="/">◈ ZENXCLOUD MC</a>
      <section className="authCard">
        <div className="eyebrow">CREATE YOUR ACCOUNT</div>
        <h1>Start building</h1>
        <p>One account for your Minecraft servers.</p>
        <form
          onSubmit={(event) => {
            event.preventDefault();
            alert("Registration API is not connected yet.");
          }}
        >
          <label>
            Display name
            <input required placeholder="Your name" />
          </label>
          <label>
            Email address
            <input type="email" required placeholder="you@example.com" />
          </label>
          <label>
            Password
            <input
              type="password"
              minLength={10}
              required
              placeholder="At least 10 characters"
            />
          </label>
          <button className="primary" type="submit">Create account →</button>
        </form>
        <small>
          Already have an account? <a href="/login">Sign in</a>
        </small>
      </section>
      <footer>POWER BEYOND HOSTING</footer>
    </main>
  );
}
