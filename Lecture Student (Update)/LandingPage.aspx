<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>StudyBro - Learn Easier, Code Smarter</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        :root {
            --primary: #40E0D0;
            --primary-dark: #2fc4b5;
            --secondary: #333333;
            --light: #ffffff;
            --gray: #f8f9fa;
            --text-muted: #6c757d;
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            line-height: 1.6;
            color: var(--secondary);
        }

        /* Navigation */
        .navbar {
            background: var(--light);
            padding: 1rem 0;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            position: fixed;
            top: 0;
            width: 100%;
            z-index: 1000;
        }

        .nav-container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 2rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .logo {
            display: flex;
            align-items: center;
            font-size: 1.5rem;
            font-weight: 700;
            color: var(--primary);
            text-decoration: none;
        }

        .logo i {
            margin-right: 0.5rem;
        }

        .nav-links {
            display: flex;
            list-style: none;
            align-items: center;
            gap: 2rem;
        }

        .nav-links a {
            text-decoration: none;
            color: var(--secondary);
            font-weight: 500;
            transition: color 0.3s ease;
        }

        .nav-links a:hover {
            color: var(--primary);
        }

        .btn-nav {
            background: var(--primary);
            color: var(--light);
            padding: 0.5rem 1rem;
            border-radius: 5px;
            text-decoration: none;
            font-weight: 600;
            transition: background 0.3s ease;
            margin-left: 0.5rem;
        }

        .btn-nav:hover {
            background: var(--primary-dark);
        }

        /* Hero Section */
        .hero {
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            color: var(--light);
            padding: 120px 0 80px;
            text-align: center;
        }

        .hero-container {
            max-width: 800px;
            margin: 0 auto;
            padding: 0 2rem;
        }

        .hero h1 {
            font-size: 3rem;
            font-weight: 700;
            margin-bottom: 1rem;
        }

        .hero p {
            font-size: 1.2rem;
            margin-bottom: 2rem;
            opacity: 0.9;
        }

        .hero-buttons {
            display: flex;
            gap: 1rem;
            justify-content: center;
            margin-bottom: 3rem;
        }

        .btn-primary {
            background: var(--light);
            color: var(--primary);
            padding: 1rem 2rem;
            border-radius: 5px;
            text-decoration: none;
            font-weight: 600;
            transition: all 0.3s ease;
        }

        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0,0,0,0.2);
        }

        .btn-secondary {
            background: transparent;
            color: var(--light);
            padding: 1rem 2rem;
            border: 2px solid var(--light);
            border-radius: 5px;
            text-decoration: none;
            font-weight: 600;
            transition: all 0.3s ease;
        }

        .btn-secondary:hover {
            background: var(--light);
            color: var(--primary);
        }

        .hero-note {
            background: rgba(255,255,255,0.1);
            padding: 1rem;
            border-radius: 5px;
            font-style: italic;
            margin-top: 2rem;
        }

        /* Container */
        .container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 2rem;
        }

        /* Section Styles */
        .section {
            padding: 4rem 0;
        }

        .section-title {
            font-size: 2.5rem;
            font-weight: 700;
            text-align: center;
            margin-bottom: 1rem;
            color: var(--secondary);
        }

        .section-subtitle {
            font-size: 1.1rem;
            text-align: center;
            color: var(--text-muted);
            margin-bottom: 3rem;
            max-width: 600px;
            margin-left: auto;
            margin-right: auto;
        }

        /* Features Section */
        .features-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 2rem;
        }

        .feature-card {
            background: var(--light);
            padding: 2rem;
            border-radius: 10px;
            text-align: center;
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
            transition: transform 0.3s ease;
        }

        .feature-card:hover {
            transform: translateY(-5px);
        }

        .feature-icon {
            font-size: 3rem;
            color: var(--primary);
            margin-bottom: 1rem;
        }

        .feature-title {
            font-size: 1.3rem;
            font-weight: 600;
            margin-bottom: 1rem;
            color: var(--secondary);
        }

        .feature-description {
            color: var(--text-muted);
            line-height: 1.6;
        }

        /* About Section */
        .about {
            background: var(--gray);
        }

        .about-content {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 2rem;
            text-align: center;
        }

        .about-card {
            background: var(--light);
            padding: 2rem;
            border-radius: 10px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.05);
        }

        .about-card i {
            font-size: 2.5rem;
            color: var(--primary);
            margin-bottom: 1rem;
        }

        .about-card h3 {
            font-size: 1.2rem;
            margin-bottom: 1rem;
            color: var(--secondary);
        }

        .about-card p {
            color: var(--text-muted);
            line-height: 1.6;
        }

        /* Topics Section */
        .topics-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 1.5rem;
        }

        .topic-card {
            background: var(--light);
            padding: 1.5rem;
            border-radius: 10px;
            text-align: center;
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
            transition: transform 0.3s ease;
        }

        .topic-card:hover {
            transform: translateY(-3px);
        }

        .topic-icon {
            font-size: 2.5rem;
            margin-bottom: 1rem;
        }

        .topic-card h3 {
            font-size: 1.1rem;
            margin-bottom: 0.5rem;
            color: var(--secondary);
        }

        .topic-card p {
            font-size: 0.9rem;
            color: var(--text-muted);
        }

        /* CTA Section */
        .cta {
            background: var(--primary);
            color: var(--light);
            text-align: center;
            padding: 4rem 0;
        }

        .cta h2 {
            font-size: 2rem;
            margin-bottom: 1rem;
        }

        .cta p {
            font-size: 1.1rem;
            margin-bottom: 2rem;
            opacity: 0.9;
        }

        /* Footer */
        .footer {
            background: var(--secondary);
            color: var(--light);
            padding: 2rem 0 1rem;
        }

        .footer-content {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 2rem;
            margin-bottom: 2rem;
        }

        .footer-section h3 {
            color: var(--primary);
            margin-bottom: 1rem;
        }

        .footer-section a {
            color: rgba(255,255,255,0.8);
            text-decoration: none;
            display: block;
            margin-bottom: 0.5rem;
            transition: color 0.3s ease;
        }

        .footer-section a:hover {
            color: var(--primary);
        }

        .footer-bottom {
            border-top: 1px solid rgba(255,255,255,0.1);
            padding-top: 1rem;
            text-align: center;
            color: rgba(255,255,255,0.7);
            font-size: 0.9rem;
        }

        /* Animation Classes */
        .fade-in {
            opacity: 0;
            transform: translateY(30px);
            transition: all 0.8s ease;
        }

        .fade-in.visible {
            opacity: 1;
            transform: translateY(0);
        }

        .slide-in-left {
            opacity: 0;
            transform: translateX(-50px);
            transition: all 0.8s ease;
        }

        .slide-in-left.visible {
            opacity: 1;
            transform: translateX(0);
        }

        .slide-in-right {
            opacity: 0;
            transform: translateX(50px);
            transition: all 0.8s ease;
        }

        .slide-in-right.visible {
            opacity: 1;
            transform: translateX(0);
        }

        .scale-in {
            opacity: 0;
            transform: scale(0.8);
            transition: all 0.6s ease;
        }

        .scale-in.visible {
            opacity: 1;
            transform: scale(1);
        }

        /* Typing Animation */
        .typing-text {
            overflow: hidden;
            border-right: 3px solid var(--light);
            white-space: nowrap;
            animation: typing 3s steps(40, end), blink-caret 0.75s step-end infinite;
        }

        @keyframes typing {
            from { width: 0; }
            to { width: 100%; }
        }

        @keyframes blink-caret {
            from, to { border-color: transparent; }
            50% { border-color: var(--light); }
        }

        /* Floating Animation */
        .floating {
            animation: floating 3s ease-in-out infinite;
        }

        @keyframes floating {
            0%, 100% { transform: translateY(0px); }
            50% { transform: translateY(-10px); }
        }

        /* Pulse Animation */
        .pulse {
            animation: pulse 2s infinite;
        }

        @keyframes pulse {
            0% { transform: scale(1); }
            50% { transform: scale(1.05); }
            100% { transform: scale(1); }
        }

        /* Counter Animation */
        .counter {
            font-size: 2rem;
            font-weight: bold;
            color: var(--primary);
        }

        /* Gradient Text Animation */
        .gradient-text {
            background: linear-gradient(-45deg, var(--primary), var(--primary-dark), var(--primary), var(--primary-dark));
            background-size: 400% 400%;
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            animation: gradientShift 3s ease infinite;
        }

        @keyframes gradientShift {
            0% { background-position: 0% 50%; }
            50% { background-position: 100% 50%; }
            100% { background-position: 0% 50%; }
        }

        /* Responsive */
        @media (max-width: 768px) {
            .nav-links {
                display: none;
            }

            .hero h1 {
                font-size: 2rem;
            }

            .hero-buttons {
                flex-direction: column;
                align-items: center;
            }

            .btn-primary, .btn-secondary {
                width: 200px;
                text-align: center;
            }

            .typing-text {
                animation: none;
                border-right: none;
                white-space: normal;
            }
        }
    </style>
</head>
<body>
    <!-- Navigation -->
    <nav class="navbar">
        <div class="nav-container">
            <a href="#" class="logo">
                <i class="fas fa-book-open"></i>
                StudyBro
            </a>
            <ul class="nav-links">
                <li><a href="#home">Home</a></li>
                <li><a href="#features">Features</a></li>
                <li><a href="#topics">Topics</a></li>
                <li><a href="#about">About</a></li>
                <li><a href="Student - Login.aspx" class="btn-nav">Login</a></li>
                <li><a href="Student - Registration.aspx" class="btn-nav">Sign Up</a></li>
            </ul>
        </div>
    </nav>

    <!-- Hero Section -->
    <section class="hero" id="home">
        <div class="hero-container">
            <h1 class="slide-in-left">StudyBro Learning Platform</h1>
            <p class="slide-in-right">A simple web application for IT students to practice programming concepts and connect with fellow learners.</p>
            <div class="hero-buttons fade-in">
                <a href="Student - Registration.aspx" class="btn-primary pulse">Join StudyBro</a>
                <a href="#about" class="btn-secondary">Learn More</a>
            </div>
            <div class="hero-note scale-in">
                <i class="fas fa-graduation-cap floating"></i>
                This is a university project created for web development coursework
            </div>
        </div>
    </section>

    <!-- Features Section -->
    <section class="section" id="features">
        <div class="container">
            <h2 class="section-title fade-in">What You Can Do</h2>
            <p class="section-subtitle fade-in">Basic features available in our learning platform</p>
            <div class="features-grid">
                <div class="feature-card fade-in">
                    <div class="feature-icon floating">
                        <i class="fas fa-user-circle"></i>
                    </div>
                    <h3 class="feature-title">Create Profile</h3>
                    <p class="feature-description">Register an account and manage your personal information and learning preferences.</p>
                </div>
                <div class="feature-card fade-in">
                    <div class="feature-icon floating">
                        <i class="fas fa-book"></i>
                    </div>
                    <h3 class="feature-title">Browse Content</h3>
                    <p class="feature-description">Access learning materials, tutorials, and resources for various programming topics.</p>
                </div>
                <div class="feature-card fade-in">
                    <div class="feature-icon floating">
                        <i class="fas fa-comments"></i>
                    </div>
                    <h3 class="feature-title">Student Forum</h3>
                    <p class="feature-description">Connect with other students, ask questions, and share your learning experience.</p>
                </div>
            </div>
        </div>
    </section>

    <!-- Topics Section -->
    <section class="section" style="background: var(--gray);" id="topics">
        <div class="container">
            <h2 class="section-title fade-in">Programming Topics</h2>
            <p class="section-subtitle fade-in">Learn about these popular programming languages and technologies</p>
            <div class="topics-grid">
                <div class="topic-card scale-in">
                    <div class="topic-icon floating" style="color: #3776ab;">
                        <i class="fab fa-python"></i>
                    </div>
                    <h3>Python</h3>
                    <p>Easy to learn programming language</p>
                </div>
                <div class="topic-card scale-in">
                    <div class="topic-icon floating" style="color: #f7df1e;">
                        <i class="fab fa-js-square"></i>
                    </div>
                    <h3>JavaScript</h3>
                    <p>Web development scripting language</p>
                </div>
                <div class="topic-card scale-in">
                    <div class="topic-icon floating" style="color: #007396;">
                        <i class="fab fa-java"></i>
                    </div>
                    <h3>Java</h3>
                    <p>Object-oriented programming language</p>
                </div>
                <div class="topic-card scale-in">
                    <div class="topic-icon floating" style="color: #e34c26;">
                        <i class="fab fa-html5"></i>
                    </div>
                    <h3>HTML/CSS</h3>
                    <p>Web page structure and styling</p>
                </div>
                <div class="topic-card scale-in">
                    <div class="topic-icon floating" style="color: #336791;">
                        <i class="fas fa-database"></i>
                    </div>
                    <h3>SQL</h3>
                    <p>Database query language</p>
                </div>
                <div class="topic-card scale-in">
                    <div class="topic-icon floating" style="color: var(--primary);">
                        <i class="fas fa-code"></i>
                    </div>
                    <h3>More Topics</h3>
                    <p>And many other programming concepts</p>
                </div>
            </div>
        </div>
    </section>

    <!-- About Section -->
    <section class="section about" id="about">
        <div class="container">
            <h2 class="section-title fade-in">About This Project</h2>
            <p class="section-subtitle fade-in">StudyBro is a university web development project</p>
            <div class="about-content">
                <div class="about-card slide-in-left">
                    <i class="fas fa-university floating"></i>
                    <h3>Academic Project</h3>
                    <p>This web application was developed as part of a university coursework assignment to demonstrate web development skills and database integration.</p>
                </div>
                <div class="about-card fade-in">
                    <i class="fas fa-users floating"></i>
                    <h3>For Students</h3>
                    <p>Designed specifically for IT students who want to have a platform to discuss programming topics and share learning resources.</p>
                </div>
                <div class="about-card slide-in-right">
                    <i class="fas fa-laptop-code floating"></i>
                    <h3>Learning Tool</h3>
                    <p>A simple platform that demonstrates basic web development concepts including user registration, profiles, and content management.</p>
                </div>
            </div>
        </div>
    </section>

    <!-- CTA Section -->
    <section class="cta">
        <div class="container">
            <h2>Ready to Get Started?</h2>
            <p>Join our student community and start exploring programming topics</p>
            <a href="Student - Registration.aspx" class="btn-primary">Create Account</a>
        </div>
    </section>

    <!-- Footer -->
    <footer class="footer">
        <div class="container">
            <div class="footer-content">
                <div class="footer-section">
                    <h3>StudyBro</h3>
                    <p>Learn Easier, Code Smarter</p>
                    <p>A university web development project for IT students.</p>
                </div>
                <div class="footer-section">
                    <h3>Quick Links</h3>
                    <a href="#home">Home</a>
                    <a href="#features">Features</a>
                    <a href="#topics">Topics</a>
                    <a href="#about">About</a>
                </div>
                <div class="footer-section">
                    <h3>Account</h3>
                    <a href="Student - Login.aspx">Login</a>
                    <a href="Student - Registration.aspx">Sign Up</a>
                    <a href="StudentProfile.aspx">Profile</a>
                </div>
                <div class="footer-section">
                    <h3>Project Info</h3>
                    <a href="#">Course: Web Applications</a>
                    <a href="#">Technology: ASP.NET</a>
                    <a href="#">Database: SQL Server</a>
                </div>
            </div>
            <div class="footer-bottom">
                <p>&copy; 2024 StudyBro - University Web Development Project</p>
            </div>
        </div>
    </footer>

    <script>
        // Intersection Observer for scroll animations
        const observerOptions = {
            threshold: 0.1,
            rootMargin: '0px 0px -50px 0px'
        };

        const observer = new IntersectionObserver(function(entries) {
            entries.forEach(entry => {
                if (entry.isIntersecting) {
                    entry.target.classList.add('visible');
                }
            });
        }, observerOptions);

        // Observe all animated elements
        document.addEventListener('DOMContentLoaded', function() {
            // Add animation classes to elements
            const animatedElements = document.querySelectorAll('.fade-in, .slide-in-left, .slide-in-right, .scale-in');
            animatedElements.forEach(el => {
                observer.observe(el);
            });

            // Staggered animation for feature cards
            const featureCards = document.querySelectorAll('.feature-card');
            featureCards.forEach((card, index) => {
                setTimeout(() => {
                    card.classList.add('visible');
                }, 200 * index);
            });

            // Staggered animation for topic cards
            const topicCards = document.querySelectorAll('.topic-card');
            topicCards.forEach((card, index) => {
                setTimeout(() => {
                    card.classList.add('visible');
                }, 100 * index);
            });

            // Trigger hero animations immediately
            setTimeout(() => {
                const heroElements = document.querySelectorAll('.hero .slide-in-left, .hero .slide-in-right, .hero .fade-in, .hero .scale-in');
                heroElements.forEach((el, index) => {
                    setTimeout(() => {
                        el.classList.add('visible');
                    }, 300 * index);
                });
            }, 500);
        });

        // Simple smooth scrolling
        document.querySelectorAll('a[href^="#"]').forEach(anchor => {
            anchor.addEventListener('click', function (e) {
                e.preventDefault();
                const target = document.querySelector(this.getAttribute('href'));
                if (target) {
                    target.scrollIntoView({
                        behavior: 'smooth'
                    });
                }
            });
        });

        // Navbar scroll effect
        window.addEventListener('scroll', function() {
            const navbar = document.querySelector('.navbar');
            if (window.scrollY > 50) {
                navbar.style.background = 'rgba(255, 255, 255, 0.95)';
                navbar.style.backdropFilter = 'blur(10px)';
            } else {
                navbar.style.background = 'var(--light)';
                navbar.style.backdropFilter = 'none';
            }
        });

        // Add hover animations to cards
        document.querySelectorAll('.feature-card, .topic-card, .about-card').forEach(card => {
            card.addEventListener('mouseenter', function() {
                this.style.transform = 'translateY(-10px) scale(1.02)';
            });
            
            card.addEventListener('mouseleave', function() {
                this.style.transform = 'translateY(0) scale(1)';
            });
        });

        // Add click animation to buttons
        document.querySelectorAll('.btn-primary, .btn-secondary, .btn-nav').forEach(btn => {
            btn.addEventListener('click', function(e) {
                // Create ripple effect
                const ripple = document.createElement('span');
                const rect = this.getBoundingClientRect();
                const size = Math.max(rect.width, rect.height);
                const x = e.clientX - rect.left - size / 2;
                const y = e.clientY - rect.top - size / 2;
                
                ripple.style.width = ripple.style.height = size + 'px';
                ripple.style.left = x + 'px';
                ripple.style.top = y + 'px';
                ripple.style.position = 'absolute';
                ripple.style.background = 'rgba(255, 255, 255, 0.3)';
                ripple.style.borderRadius = '50%';
                ripple.style.transform = 'scale(0)';
                ripple.style.animation = 'ripple 0.6s linear';
                ripple.style.pointerEvents = 'none';
                
                this.style.position = 'relative';
                this.style.overflow = 'hidden';
                this.appendChild(ripple);
                
                setTimeout(() => {
                    ripple.remove();
                }, 600);
            });
        });

        // Add ripple animation keyframes
        const style = document.createElement('style');
        style.textContent = `
            @keyframes ripple {
                to {
                    transform: scale(2);
                    opacity: 0;
                }
            }
        `;
        document.head.appendChild(style);

        // Parallax effect for hero section
        window.addEventListener('scroll', function() {
            const scrolled = window.pageYOffset;
            const hero = document.querySelector('.hero');
            if (hero) {
                hero.style.transform = `translateY(${scrolled * 0.5}px)`;
            }
        });

        // Add loading animation
        window.addEventListener('load', function() {
            document.body.style.overflow = 'visible';
            
            // Add a subtle entrance animation to the whole page
            document.body.style.opacity = '0';
            document.body.style.transition = 'opacity 0.5s ease';
            
            setTimeout(() => {
                document.body.style.opacity = '1';
            }, 100);
        });

        // Add typing effect to hero title (optional - can be enabled)
        function addTypingEffect() {
            const heroTitle = document.querySelector('.hero h1');
            if (heroTitle) {
                const text = heroTitle.textContent;
                heroTitle.textContent = '';
                heroTitle.classList.add('typing-text');
                
                let i = 0;
                const typeWriter = () => {
                    if (i < text.length) {
                        heroTitle.textContent += text.charAt(i);
                        i++;
                        setTimeout(typeWriter, 100);
                    } else {
                        heroTitle.style.borderRight = 'none';
                    }
                };
                
                setTimeout(typeWriter, 1000);
            }
        }

        // Uncomment the line below to enable typing effect
        // addTypingEffect();
    </script>
</body>
</html>