<?php
// Khedut Hisab - Premium Digital Agriculture Ledger
// Single File Application with Professional Design
?>
<!DOCTYPE html>
<html lang="gu">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Khedut Hisab - Premium Farm Management Solution</title>
    <link rel="icon" type="image/png" href="icon.png">
    <link
        href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;900&family=Playfair+Display:wght@700;900&display=swap"
        rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/animate.css/4.1.1/animate.min.css" />
    <link href="https://unpkg.com/aos@2.3.1/dist/aos.css" rel="stylesheet">
    <style>
        :root {
            --primary-dark: #0F3D2F;
            --primary: #1B4332;
            --primary-light: #2D6A4F;
            --accent: #52B788;
            --accent-light: #74C69D;
            --earth: #8B6F47;
            --success: #40916C;
            --warning: #D4A574;
            --danger: #E76F51;
            --text: #ffffff;
            --text-muted: rgba(255, 255, 255, 0.65);
            --text-light: rgba(255, 255, 255, 0.35);
            --bg: #081C15;
            --bg-secondary: #0F2818;
            --card-bg: rgba(27, 67, 50, 0.35);
            --card-bg-light: rgba(82, 183, 136, 0.06);
            --border: rgba(82, 183, 136, 0.12);
            --border-light: rgba(255, 255, 255, 0.06);
            --shadow: 0 20px 50px rgba(0, 0, 0, 0.35);
            --shadow-lg: 0 30px 80px rgba(0, 0, 0, 0.45);
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Outfit', sans-serif;
            scroll-behavior: smooth;
        }

        html,
        body {
            width: 100%;
            overflow-x: hidden;
        }

        body {
            background: linear-gradient(135deg, var(--bg) 0%, var(--bg-secondary) 100%);
            color: var(--text);
            line-height: 1.7;
            position: relative;
        }

        /* Premium Background */
        .bg-gradient {
            position: fixed;
            width: 100%;
            height: 100%;
            top: 0;
            left: 0;
            background:
                radial-gradient(circle at 20% 50%, rgba(82, 183, 136, 0.08) 0%, transparent 50%),
                radial-gradient(circle at 80% 80%, rgba(27, 67, 50, 0.08) 0%, transparent 50%);
            pointer-events: none;
            z-index: -1;
        }

        /* Navigation */
        nav {
            position: fixed;
            top: 0;
            width: 100%;
            padding: 22px 60px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            z-index: 1000;
            background: rgba(8, 28, 21, 0.3);
            backdrop-filter: blur(40px);
            border-bottom: 1px solid var(--border);
            transition: all 0.4s ease;
        }

        nav.scrolled {
            background: rgba(8, 28, 21, 0.6);
            padding: 16px 60px;
            box-shadow: var(--shadow);
            border-bottom: 1px solid var(--border);
        }

        .nav-logo {
            display: flex;
            align-items: center;
            gap: 14px;
            font-size: 1.85rem;
            font-weight: 900;
            color: #fff;
            text-decoration: none;
            transition: all 0.3s ease;
            font-family: 'Playfair Display', serif;
            letter-spacing: -1px;
        }

        .nav-logo:hover {
            transform: translateX(6px);
        }

        .nav-logo i {
            font-size: 2.3rem;
            background: linear-gradient(135deg, var(--accent), var(--accent-light));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        .nav-center {
            display: flex;
            gap: 55px;
        }

        .nav-center a {
            color: var(--text-muted);
            text-decoration: none;
            font-weight: 500;
            transition: all 0.3s ease;
            position: relative;
            font-size: 0.95rem;
            letter-spacing: 0.3px;
        }

        .nav-center a::after {
            content: '';
            position: absolute;
            bottom: -8px;
            left: 0;
            width: 0;
            height: 2px;
            background: var(--accent);
            transition: width 0.3s ease;
        }

        .nav-center a:hover {
            color: var(--accent);
        }

        .nav-center a:hover::after {
            width: 100%;
        }

        .nav-actions {
            display: flex;
            gap: 20px;
            align-items: center;
        }

        .btn-nav {
            padding: 14px 32px;
            background: linear-gradient(135deg, var(--accent), var(--accent-light));
            color: var(--primary);
            border: none;
            border-radius: 14px;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.3s ease;
            font-size: 0.95rem;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            letter-spacing: 0.5px;
        }

        .btn-nav:hover {
            transform: translateY(-4px);
            box-shadow: 0 20px 50px rgba(82, 183, 136, 0.35);
        }

        /* Hero Section */
        .hero {
            position: relative;
            min-height: 110vh;
            display: flex;
            align-items: center;
            padding: 160px 60px 80px;
            overflow: hidden;
            margin-top: 60px;
        }

        .hero-content {
            max-width: 700px;
            z-index: 2;
            animation: fadeInUp 0.9s ease forwards;
        }

        @keyframes fadeInUp {
            from {
                opacity: 0;
                transform: translateY(40px);
            }

            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .hero-badge {
            display: inline-flex;
            align-items: center;
            gap: 12px;
            background: rgba(82, 183, 136, 0.08);
            padding: 14px 28px;
            border-radius: 50px;
            border: 1.5px solid var(--border);
            color: var(--accent);
            font-weight: 700;
            margin-bottom: 35px;
            font-size: 0.92rem;
            letter-spacing: 0.5px;
        }

        .hero-badge i {
            font-size: 1.2rem;
            animation: pulse 2.5s ease-in-out infinite;
        }

        @keyframes pulse {

            0%,
            100% {
                opacity: 1;
            }

            50% {
                opacity: 0.6;
            }
        }

        h1 {
            font-size: clamp(2.8rem, 11vw, 5rem);
            font-weight: 900;
            line-height: 1.1;
            margin-bottom: 28px;
            font-family: 'Playfair Display', serif;
            letter-spacing: -2px;
            color: #fff;
        }

        .hero h1 span {
            background: linear-gradient(135deg, var(--accent), var(--accent-light));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        .hero-tagline {
            font-size: 1.25rem;
            color: var(--text-muted);
            margin-bottom: 45px;
            line-height: 1.8;
            max-width: 650px;
        }

        .hero-cta {
            display: flex;
            gap: 22px;
            flex-wrap: wrap;
        }

        .btn {
            display: inline-flex;
            align-items: center;
            gap: 12px;
            padding: 20px 45px;
            border-radius: 18px;
            font-weight: 700;
            font-size: 1.05rem;
            text-decoration: none;
            transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
            cursor: pointer;
            border: 2px solid transparent;
            letter-spacing: 0.5px;
        }

        .btn-primary {
            background: linear-gradient(135deg, var(--accent), var(--accent-light));
            color: var(--primary);
            box-shadow: 0 20px 50px rgba(82, 183, 136, 0.3);
        }

        .btn-primary:hover {
            transform: translateY(-6px);
            box-shadow: 0 30px 70px rgba(82, 183, 136, 0.4);
        }

        .btn-secondary {
            background: transparent;
            color: var(--accent);
            border: 2px solid var(--accent);
        }

        .btn-secondary:hover {
            background: rgba(82, 183, 136, 0.08);
            transform: translateY(-6px);
        }

        /* Premium Farm Illustration SVG */
        .hero-visual {
            position: absolute;
            right: 60px;
            top: 50%;
            transform: translateY(-50%);
            width: 550px;
            height: 450px;
            animation: float 3.5s ease-in-out infinite;
            z-index: 1;
        }

        @keyframes float {

            0%,
            100% {
                transform: translateY(-50%);
            }

            50% {
                transform: translateY(-43%);
            }
        }

        /* Farm Container */
        .farm-scene {
            width: 100%;
            height: 100%;
            background: linear-gradient(180deg, rgba(82, 183, 136, 0.12) 0%, rgba(139, 111, 71, 0.1) 100%);
            border-radius: 35px;
            position: relative;
            overflow: hidden;
            border: 1.5px solid rgba(82, 183, 136, 0.18);
            box-shadow: 0 30px 80px rgba(82, 183, 136, 0.1);
        }

        /* Sky */
        .sky {
            position: absolute;
            width: 100%;
            height: 60%;
            top: 0;
            background: linear-gradient(180deg, rgba(82, 183, 136, 0.15) 0%, rgba(82, 183, 136, 0.03) 100%);
            overflow: hidden;
        }

        /* Sun */
        .sun {
            position: absolute;
            width: 100px;
            height: 100px;
            background: radial-gradient(circle at 30% 30%, rgba(255, 230, 120, 0.9), rgba(212, 165, 116, 0.8));
            border-radius: 50%;
            top: 30px;
            right: 40px;
            box-shadow: 0 0 60px rgba(212, 165, 116, 0.5), inset -30px -30px 60px rgba(0, 0, 0, 0.2);
            animation: sunGlow 4s ease-in-out infinite;
        }

        @keyframes sunGlow {

            0%,
            100% {
                box-shadow: 0 0 60px rgba(212, 165, 116, 0.5), inset -30px -30px 60px rgba(0, 0, 0, 0.2);
            }

            50% {
                box-shadow: 0 0 80px rgba(212, 165, 116, 0.7), inset -30px -30px 60px rgba(0, 0, 0, 0.15);
            }
        }

        /* Rain */
        .rain-drop {
            position: absolute;
            width: 2px;
            height: 12px;
            background: linear-gradient(180deg, rgba(82, 183, 136, 0.8), transparent);
            opacity: 0;
            animation: rainFall 0.9s ease-in infinite;
        }

        @keyframes rainFall {
            0% {
                transform: translateY(-10px);
                opacity: 0;
            }

            10% {
                opacity: 0.8;
            }

            90% {
                opacity: 0.8;
            }

            100% {
                transform: translateY(180px);
                opacity: 0;
            }
        }

        /* Ground */
        .ground {
            position: absolute;
            width: 100%;
            height: 40%;
            bottom: 0;
            background: linear-gradient(180deg, rgba(139, 111, 71, 0.25) 0%, rgba(15, 61, 47, 0.3) 100%);
            overflow: hidden;
        }

        /* Trees */
        .tree {
            position: absolute;
            bottom: 10%;
            animation: sway 3.5s ease-in-out infinite;
        }

        .tree-1 {
            left: 8%;
            animation-delay: 0s;
        }

        .tree-2 {
            left: 38%;
            animation-delay: 0.7s;
        }

        .tree-3 {
            right: 15%;
            animation-delay: 1.4s;
        }

        @keyframes sway {

            0%,
            100% {
                transform: translateX(0) rotate(0deg);
            }

            50% {
                transform: translateX(6px) rotate(1.5deg);
            }
        }

        .tree-crown {
            width: 95px;
            height: 85px;
            background: radial-gradient(circle at 35% 35%, rgba(82, 183, 136, 0.8), rgba(64, 145, 108, 0.9));
            border-radius: 50%;
            box-shadow: inset -20px -20px 40px rgba(0, 0, 0, 0.3), -10px 15px 30px rgba(0, 0, 0, 0.25);
            margin: 0 auto -15px;
        }

        .tree-trunk {
            width: 32px;
            height: 90px;
            background: linear-gradient(90deg, #704214, #8B6F47, #704214);
            margin: 0 auto;
            border-radius: 3px;
            box-shadow: inset 0 2px 5px rgba(0, 0, 0, 0.5);
        }

        /* Farmers with tools */
        .farmer {
            position: absolute;
            bottom: 42%;
            animation: farmWalk 10s ease-in-out infinite;
        }

        .farmer-1 {
            left: 12%;
            animation-delay: 0s;
        }

        .farmer-2 {
            right: 12%;
            animation-direction: reverse;
            animation-delay: 2s;
        }

        @keyframes farmWalk {
            0% {
                transform: translateX(0px);
            }

            50% {
                transform: translateX(50px);
            }

            100% {
                transform: translateX(0px);
            }
        }

        .farmer-head {
            width: 18px;
            height: 18px;
            background: radial-gradient(circle at 35% 35%, #C17A6F, #A0635B);
            border-radius: 50%;
            margin: 0 auto 4px;
            box-shadow: inset -4px -4px 8px rgba(0, 0, 0, 0.4);
        }

        .farmer-body {
            width: 22px;
            height: 28px;
            background: linear-gradient(135deg, var(--accent) 0%, #469070 100%);
            border-radius: 4px;
            margin: 0 auto 3px;
            box-shadow: inset -3px -3px 6px rgba(0, 0, 0, 0.2);
        }

        .farmer-tool {
            width: 5px;
            height: 28px;
            background: linear-gradient(90deg, #704214, #8B6F47);
            margin: -5px auto 0;
            transform: rotate(45deg);
            border-radius: 2px;
            box-shadow: -2px 2px 4px rgba(0, 0, 0, 0.4);
        }

        /* Field/Crops */
        .field {
            position: absolute;
            bottom: 35%;
            left: 45%;
            transform: translateX(-50%);
            width: 140px;
            height: 50px;
            background: repeating-linear-gradient(90deg,
                    rgba(64, 145, 108, 0.7),
                    rgba(64, 145, 108, 0.7) 8px,
                    rgba(82, 183, 136, 0.5) 8px,
                    rgba(82, 183, 136, 0.5) 16px);
            border-radius: 4px;
            animation: cropGrow 4.5s ease-in-out infinite;
            box-shadow: inset -5px 5px 15px rgba(0, 0, 0, 0.25);
        }

        @keyframes cropGrow {

            0%,
            100% {
                height: 50px;
                opacity: 0.7;
            }

            50% {
                height: 70px;
                opacity: 0.9;
            }
        }

        /* Clouds */
        .cloud {
            position: absolute;
            background: radial-gradient(ellipse, rgba(255, 255, 255, 0.25), rgba(255, 255, 255, 0.05));
            border-radius: 50px;
            animation: cloudFloat 18s linear infinite;
            box-shadow: inset -10px -5px 20px rgba(0, 0, 0, 0.15);
        }

        .cloud-1 {
            width: 110px;
            height: 35px;
            top: 15%;
            left: -110px;
            animation-duration: 22s;
        }

        .cloud-2 {
            width: 95px;
            height: 30px;
            top: 32%;
            right: -95px;
            animation-duration: 20s;
            animation-direction: reverse;
        }

        @keyframes cloudFloat {
            0% {
                transform: translateX(0px);
            }

            100% {
                transform: translateX(1300px);
            }
        }

        /* Stats Section */
        .stats-section {
            position: relative;
            padding: 120px 60px;
            margin: 100px 60px;
            background: linear-gradient(135deg, rgba(27, 67, 50, 0.25), rgba(82, 183, 136, 0.08));
            border-radius: 45px;
            border: 1px solid var(--border);
            overflow: hidden;
        }

        .stats-section::before {
            content: '';
            position: absolute;
            top: -50%;
            right: -20%;
            width: 400px;
            height: 400px;
            background: radial-gradient(circle, rgba(82, 183, 136, 0.08) 0%, transparent 70%);
            border-radius: 50%;
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 70px;
            position: relative;
            z-index: 2;
        }

        .stat-card {
            text-align: center;
            transform: translateY(0);
            transition: all 0.5s ease;
            padding: 20px;
        }

        .stat-card:hover {
            transform: translateY(-15px);
        }

        .stat-number {
            font-size: 3.8rem;
            font-weight: 900;
            background: linear-gradient(135deg, var(--accent), var(--accent-light));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            display: block;
            margin-bottom: 12px;
            font-family: 'Playfair Display', serif;
        }

        .stat-label {
            color: var(--text-muted);
            font-weight: 600;
            letter-spacing: 1.8px;
            font-size: 0.82rem;
            text-transform: uppercase;
        }

        /* Features Section */
        .features-section {
            padding: 140px 60px;
            background: linear-gradient(180deg, transparent, rgba(27, 67, 50, 0.08));
        }

        .section-header {
            text-align: center;
            margin-bottom: 90px;
            animation: fadeInUp 0.9s ease forwards;
        }

        .section-header h2 {
            font-size: clamp(2.2rem, 8vw, 3.8rem);
            font-weight: 900;
            margin-bottom: 25px;
            font-family: 'Playfair Display', serif;
            letter-spacing: -1px;
        }

        .section-header h2 span {
            background: linear-gradient(135deg, var(--accent), var(--accent-light));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        .section-header p {
            color: var(--text-muted);
            font-size: 1.15rem;
            max-width: 700px;
            margin: 0 auto;
            line-height: 1.8;
        }

        .features-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(330px, 1fr));
            gap: 45px;
            margin-bottom: 60px;
        }

        .feature-card {
            background: linear-gradient(135deg, rgba(27, 67, 50, 0.3), rgba(82, 183, 136, 0.05));
            border: 1px solid var(--border);
            padding: 55px 45px;
            border-radius: 28px;
            transition: all 0.5s cubic-bezier(0.175, 0.885, 0.32, 1.275);
            backdrop-filter: blur(10px);
            position: relative;
            overflow: hidden;
        }

        .feature-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: -100%;
            width: 100%;
            height: 100%;
            background: linear-gradient(135deg, rgba(82, 183, 136, 0.08), transparent);
            transition: left 0.5s ease;
        }

        .feature-card:hover::before {
            left: 100%;
        }

        .feature-card:hover {
            background: linear-gradient(135deg, rgba(82, 183, 136, 0.12), rgba(27, 67, 50, 0.2));
            border-color: var(--accent);
            transform: translateY(-20px);
            box-shadow: 0 40px 80px rgba(82, 183, 136, 0.18);
        }

        .feature-icon {
            width: 80px;
            height: 80px;
            background: linear-gradient(135deg, rgba(82, 183, 136, 0.18), rgba(82, 183, 136, 0.05));
            border-radius: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 30px;
            font-size: 2.2rem;
            color: var(--accent);
            border: 1px solid var(--border);
            transition: all 0.5s ease;
            position: relative;
            z-index: 2;
        }

        .feature-card:hover .feature-icon {
            background: linear-gradient(135deg, var(--accent), var(--accent-light));
            color: var(--primary);
            transform: scale(1.15) rotate(8deg);
            box-shadow: 0 20px 40px rgba(82, 183, 136, 0.25);
        }

        .feature-card h3 {
            font-size: 1.5rem;
            margin-bottom: 18px;
            font-weight: 700;
            position: relative;
            z-index: 2;
        }

        .feature-card p {
            color: var(--text-muted);
            line-height: 1.8;
            font-size: 0.98rem;
            position: relative;
            z-index: 2;
        }

        /* Farmer Tools Section */
        .tools-section {
            padding: 140px 60px;
            background: linear-gradient(180deg, rgba(27, 67, 50, 0.08), transparent);
        }

        .tools-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 45px;
            margin-top: 90px;
        }

        .tool-card {
            background: linear-gradient(135deg, rgba(82, 183, 136, 0.1), rgba(27, 67, 50, 0.15));
            border: 1px solid var(--border);
            padding: 55px 40px;
            border-radius: 28px;
            text-align: center;
            transition: all 0.5s ease;
            position: relative;
            overflow: hidden;
        }

        .tool-card::after {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: radial-gradient(circle at center, rgba(82, 183, 136, 0.08), transparent);
            opacity: 0;
            transition: opacity 0.5s ease;
        }

        .tool-card:hover {
            background: linear-gradient(135deg, rgba(82, 183, 136, 0.18), rgba(27, 67, 50, 0.25));
            transform: translateY(-20px);
            border-color: var(--accent);
            box-shadow: 0 40px 80px rgba(82, 183, 136, 0.18);
        }

        .tool-card:hover::after {
            opacity: 1;
        }

        .tool-icon {
            font-size: 3.8rem;
            color: var(--accent);
            margin-bottom: 25px;
            animation: toolFloat 3.5s ease-in-out infinite;
            transition: all 0.5s ease;
            position: relative;
            z-index: 2;
        }

        .tool-card:hover .tool-icon {
            transform: scale(1.25) rotate(12deg);
            animation: none;
        }

        @keyframes toolFloat {

            0%,
            100% {
                transform: translateY(0px);
            }

            50% {
                transform: translateY(-18px);
            }
        }

        .tool-card h3 {
            font-size: 1.4rem;
            margin-bottom: 18px;
            font-weight: 700;
            position: relative;
            z-index: 2;
        }

        .tool-card p {
            color: var(--text-muted);
            font-size: 0.98rem;
            line-height: 1.8;
            position: relative;
            z-index: 2;
        }

        /* How It Works */
        .how-section {
            padding: 140px 60px;
            background: linear-gradient(180deg, rgba(27, 67, 50, 0.08), transparent);
        }

        .steps-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 55px;
            margin-top: 90px;
            position: relative;
        }

        .step-card {
            text-align: center;
            position: relative;
            z-index: 2;
        }

        .step-number {
            width: 100px;
            height: 100px;
            background: linear-gradient(135deg, var(--primary-light), var(--primary));
            color: var(--accent);
            font-size: 2.2rem;
            font-weight: 900;
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: 24px;
            margin: 0 auto 35px;
            border: 2px solid var(--accent);
            position: relative;
            box-shadow: 0 25px 60px rgba(82, 183, 136, 0.25);
            transition: all 0.5s ease;
            font-family: 'Playfair Display', serif;
        }

        .step-card:hover .step-number {
            transform: scale(1.15) rotate(-6deg);
            box-shadow: 0 35px 80px rgba(82, 183, 136, 0.35);
        }

        .step-card h3 {
            font-size: 1.45rem;
            margin-bottom: 18px;
            font-weight: 700;
        }

        .step-card p {
            color: var(--text-muted);
            line-height: 1.8;
            font-size: 0.98rem;
        }

        /* Download Section */
        .download-section {
            padding: 140px 60px;
            text-align: center;
            background: linear-gradient(135deg, rgba(27, 67, 50, 0.25), rgba(82, 183, 136, 0.08));
        }

        .download-card {
            max-width: 950px;
            margin: 0 auto;
            background: linear-gradient(135deg, rgba(27, 67, 50, 0.4), rgba(82, 183, 136, 0.12));
            padding: 90px 70px;
            border-radius: 40px;
            border: 1px solid var(--border);
            position: relative;
            overflow: hidden;
        }

        .download-card::before {
            content: '';
            position: absolute;
            top: -100px;
            right: -100px;
            width: 300px;
            height: 300px;
            background: radial-gradient(circle, rgba(82, 183, 136, 0.08) 0%, transparent 70%);
            border-radius: 50%;
        }

        .download-content {
            position: relative;
            z-index: 2;
        }

        .download-icon {
            font-size: 4.5rem;
            color: var(--accent);
            margin-bottom: 35px;
            animation: bounce 2.5s ease-in-out infinite;
        }

        @keyframes bounce {

            0%,
            100% {
                transform: translateY(0);
            }

            50% {
                transform: translateY(-25px);
            }
        }

        .download-card h2 {
            font-size: 3.2rem;
            margin-bottom: 25px;
            font-family: 'Playfair Display', serif;
            font-weight: 900;
        }

        .download-card p {
            font-size: 1.15rem;
            color: var(--text-muted);
            margin-bottom: 55px;
            max-width: 750px;
            margin-left: auto;
            margin-right: auto;
            line-height: 1.8;
        }

        .download-buttons {
            display: flex;
            gap: 25px;
            justify-content: center;
            flex-wrap: wrap;
            margin-bottom: 50px;
        }

        .download-info {
            display: flex;
            justify-content: center;
            gap: 50px;
            margin-top: 60px;
            padding-top: 60px;
            border-top: 1px solid var(--border);
            flex-wrap: wrap;
        }

        .download-info-item {
            text-align: center;
        }

        .download-info-label {
            color: var(--text-muted);
            font-size: 0.8rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 1.2px;
            margin-bottom: 10px;
        }

        .download-info-value {
            font-size: 1.15rem;
            font-weight: 700;
            color: var(--accent);
            letter-spacing: 0.5px;
        }

        /* Footer */
        footer {
            background: linear-gradient(180deg, rgba(0, 0, 0, 0.15), rgba(0, 0, 0, 0.35));
            padding: 120px 60px 60px;
            border-top: 1px solid var(--border);
        }

        .footer-content {
            max-width: 1400px;
            margin: 0 auto;
        }

        .footer-grid {
            display: grid;
            grid-template-columns: 2fr 1fr 1fr 1fr;
            gap: 90px;
            margin-bottom: 90px;
        }

        .footer-brand {
            display: flex;
            flex-direction: column;
            gap: 25px;
        }

        .footer-logo {
            display: flex;
            align-items: center;
            gap: 14px;
            font-size: 2.1rem;
            font-weight: 900;
            color: #fff;
            text-decoration: none;
            font-family: 'Playfair Display', serif;
        }

        .footer-logo i {
            font-size: 2.7rem;
            color: var(--accent);
        }

        .footer-desc {
            color: var(--text-muted);
            line-height: 1.9;
            font-size: 0.98rem;
        }

        .footer-links h4 {
            margin-bottom: 35px;
            font-size: 1.15rem;
            font-weight: 700;
        }

        .footer-links ul {
            list-style: none;
        }

        .footer-links li {
            margin-bottom: 18px;
        }

        .footer-links a {
            color: var(--text-muted);
            text-decoration: none;
            transition: all 0.3s ease;
            display: inline-flex;
            align-items: center;
            gap: 10px;
            font-size: 0.95rem;
        }

        .footer-links a:hover {
            color: var(--accent);
            transform: translateX(6px);
        }

        .footer-bottom {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding-top: 60px;
            border-top: 1px solid var(--border);
            color: var(--text-light);
            font-size: 0.9rem;
            flex-wrap: wrap;
            gap: 25px;
        }

        .footer-socials {
            display: flex;
            gap: 20px;
        }

        .footer-socials a {
            width: 50px;
            height: 50px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: rgba(82, 183, 136, 0.08);
            border-radius: 14px;
            color: var(--accent);
            text-decoration: none;
            transition: all 0.3s ease;
            border: 1px solid var(--border-light);
            font-size: 1.1rem;
        }

        .footer-socials a:hover {
            background: var(--accent);
            color: var(--primary);
            transform: translateY(-6px);
            border-color: var(--accent);
        }

        /* Responsive */
        @media (max-width: 1200px) {
            nav {
                padding: 16px 40px;
            }

            .nav-center {
                gap: 35px;
            }

            .hero {
                padding: 140px 40px 60px;
            }

            .hero-visual {
                width: 450px;
                height: 380px;
                right: 30px;
            }

            .footer-grid {
                grid-template-columns: 1fr 1fr;
                gap: 50px;
            }

            section {
                padding: 100px 40px;
            }

            .stats-section,
            .download-card {
                margin-left: 40px;
                margin-right: 40px;
            }
        }

        @media (max-width: 768px) {
            nav {
                padding: 14px 25px;
            }

            .nav-center {
                display: none;
            }

            .nav-logo {
                font-size: 1.4rem;
            }

            .hero {
                padding: 130px 25px 50px;
                margin-top: 50px;
            }

            .hero-visual {
                display: none;
            }

            .hero-content {
                max-width: 100%;
            }

            h1 {
                font-size: 2.2rem;
                margin-bottom: 20px;
            }

            .hero-badge {
                padding: 11px 18px;
                font-size: 0.85rem;
            }

            .hero-tagline {
                font-size: 1.05rem;
                margin-bottom: 30px;
            }

            .hero-cta {
                flex-direction: column;
                gap: 12px;
            }

            .btn {
                width: 100%;
                justify-content: center;
                padding: 16px 35px;
            }

            .features-grid,
            .tools-grid,
            .steps-grid {
                grid-template-columns: 1fr;
                gap: 30px;
            }

            .stats-grid {
                grid-template-columns: repeat(2, 1fr);
                gap: 50px;
            }

            .section-header h2 {
                font-size: 2rem;
            }

            .footer-grid {
                grid-template-columns: 1fr;
                gap: 40px;
            }

            .footer-bottom {
                flex-direction: column;
                text-align: center;
            }

            .stats-section,
            .download-section {
                margin: 60px 25px;
            }

            .download-card {
                padding: 50px 35px;
            }

            .download-card h2 {
                font-size: 2.2rem;
            }

            .download-info {
                gap: 25px;
            }

            section {
                padding: 80px 25px;
            }
        }

        /* Animations */
        .fade-in {
            animation: fadeInUp 0.9s ease forwards;
        }

        .delay-1 {
            animation-delay: 0.1s;
        }

        .delay-2 {
            animation-delay: 0.2s;
        }

        .delay-3 {
            animation-delay: 0.3s;
        }

        .delay-4 {
            animation-delay: 0.4s;
        }
    </style>
</head>

<body>
    <div class="bg-gradient"></div>

    <!-- Navigation -->
    <nav id="navbar">
        <a href="#" class="nav-logo">
            <img src="icon.png" alt="Logo" style="height: 45px; width: 45px; border-radius: 12px; object-fit: cover;">
            Khedut Hisab
        </a>
        <div class="nav-center">
            <a href="#features">Features</a>
            <a href="#tools">Tools</a>
            <a href="#how-it-works">How it Works</a>
            <a href="#download">Download</a>
        </div>
        <div class="nav-actions">
            <a href="#download" class="btn-nav">
                <i class="fas fa-download"></i>
                Download Now
            </a>
        </div>
    </nav>

    <!-- Hero Section -->
    <section class="hero">
        <div class="hero-content">
            <div class="hero-badge">
                <i class="fas fa-star"></i>
                Premium Farm Management Solution
            </div>
            <h1>Transform Your <span>Agricultural Journey</span></h1>
            <p class="hero-tagline">A premium digital solution designed for modern Indian farmers. Manage your farm
                accounts, expenses, labor, and income with complete ease and confidence.</p>
            <div class="hero-cta">
                <a href="#download" class="btn btn-primary">
                    <i class="fas fa-download"></i>
                    Download Now
                </a>
                <a href="#features" class="btn btn-secondary">
                    <i class="fas fa-arrow-right"></i>
                    Explore Features
                </a>
            </div>
        </div>
        <div class="hero-visual" style="perspective: 1000px;">
            <div class="animate__animated animate__fadeInRight" style="position: relative; transform: rotateY(-15deg) rotateX(10deg); transition: all 0.5s ease;">
                <img src="icon.png" alt="App Icon" style="width: 380px; height: 380px; border-radius: 80px; box-shadow: 30px 40px 100px rgba(0,0,0,0.5); border: 15px solid rgba(255,255,255,0.1); background: var(--primary); padding: 20px; object-fit: contain;">
                <div style="position: absolute; bottom: -20px; right: -20px; background: var(--accent); color: var(--primary); padding: 15px 25px; border-radius: 18px; font-weight: 900; font-size: 1.3rem; box-shadow: 10px 15px 30px rgba(0,0,0,0.3); z-index: 5;">
                    V2.5.0 PRO
                </div>
                <!-- Floating Decorative Circles -->
                <div style="position: absolute; top: -40px; left: -40px; width: 120px; height: 120px; border: 2px solid var(--accent); border-radius: 50%; opacity: 0.3; animation: pulse 3s infinite;"></div>
                <div style="position: absolute; bottom: 40px; left: -60px; width: 80px; height: 80px; background: var(--accent); border-radius: 50%; opacity: 0.1; filter: blur(20px);"></div>
            </div>
        </div>
    </section>

    <!-- Stats Section -->
    <section class="stats-section">
        <div class="stats-grid">
            <div class="stat-card fade-in delay-1" data-aos="fade-up">
                <span class="stat-number">50K+</span>
                <span class="stat-label">Active Farmers</span>
            </div>
            <div class="stat-card fade-in delay-2" data-aos="fade-up" data-aos-delay="100">
                <span class="stat-number">1M+</span>
                <span class="stat-label">Records Managed</span>
            </div>
            <div class="stat-card fade-in delay-3" data-aos="fade-up" data-aos-delay="200">
                <span class="stat-number">100%</span>
                <span class="stat-label">Secure & Encrypted</span>
            </div>
        </div>
    </section>

    <!-- Features Section -->
    <section id="features" class="features-section">
        <div class="section-header" data-aos="fade-up">
            <h2>Premium <span>Features</span> Built for Excellence</h2>
            <p>Everything you need to manage your farm professionally and profitably</p>
        </div>
        <div class="features-grid">
            <div class="feature-card fade-in delay-1" data-aos="fade-up">
                <div class="feature-icon">
                    <i class="fas fa-users"></i>
                </div>
                <h3>Multi-User Support</h3>
                <p>Create separate accounts for family members and share farm data securely with role-based permissions.
                </p>
            </div>
            <div class="feature-card fade-in delay-2" data-aos="fade-up" data-aos-delay="100">
                <div class="feature-icon">
                    <i class="fas fa-fingerprint"></i>
                </div>
                <h3>Biometric Security</h3>
                <p>Secure your data with advanced fingerprint and face recognition technology. No passwords to remember.
                </p>
            </div>
            <div class="feature-card fade-in delay-3" data-aos="fade-up" data-aos-delay="200">
                <div class="feature-icon">
                    <i class="fas fa-file-pdf"></i>
                </div>
                <h3>Smart Reports</h3>
                <p>Generate detailed PDF reports for labor expenses, cash withdrawals, and seasonal summaries instantly.
                </p>
            </div>
            <div class="feature-card fade-in delay-4" data-aos="fade-up" data-aos-delay="300">
                <div class="feature-icon">
                    <i class="fas fa-cloud-upload-alt"></i>
                </div>
                <h3>Auto Cloud Sync</h3>
                <p>Your data syncs automatically to secure cloud storage. Never lose your records even if phone is lost.
                </p>
            </div>
            <div class="feature-card fade-in delay-1" data-aos="fade-up" data-aos-delay="400">
                <div class="feature-icon">
                    <i class="fas fa-language"></i>
                </div>
                <h3>Gujarati Native</h3>
                <p>Complete application in native Gujarati language for better understanding and easier daily usage.</p>
            </div>
            <div class="feature-card fade-in delay-2" data-aos="fade-up" data-aos-delay="500">
                <div class="feature-icon">
                    <i class="fas fa-chart-line"></i>
                </div>
                <h3>Advanced Analytics</h3>
                <p>Detailed profit/loss analysis, seasonal trends, and expense breakdowns to optimize your farming
                    decisions.</p>
            </div>
        </div>
    </section>

    <!-- Farmer Tools Section -->
    <section id="tools" class="tools-section">
        <div class="section-header" data-aos="fade-up">
            <h2>Essential <span>Farmer Tools</span> & Resources</h2>
            <p>Comprehensive solutions designed specifically for Indian agricultural needs</p>
        </div>
        <div class="tools-grid">
            <div class="tool-card fade-in delay-1" data-aos="fade-up">
                <div class="tool-icon">
                    <i class="fas fa-book"></i>
                </div>
                <h3>Digital Ledger</h3>
                <p>Maintain complete farm accounting with automated ledger entries and balance calculations.</p>
            </div>
            <div class="tool-card fade-in delay-2" data-aos="fade-up" data-aos-delay="100">
                <div class="tool-icon">
                    <i class="fas fa-users-cog"></i>
                </div>
                <h3>Labor Management</h3>
                <p>Track worker names, daily wages, attendance, and generate accurate payment calculations.</p>
            </div>
            <div class="tool-card fade-in delay-3" data-aos="fade-up" data-aos-delay="200">
                <div class="tool-icon">
                    <i class="fas fa-shopping-cart"></i>
                </div>
                <h3>Expense Tracking</h3>
                <p>Record and categorize all farm expenses including seeds, fertilizers, equipment, and utilities.</p>
            </div>
            <div class="tool-card fade-in delay-4" data-aos="fade-up" data-aos-delay="300">
                <div class="tool-icon">
                    <i class="fas fa-seedling"></i>
                </div>
                <h3>Season Planning</h3>
                <p>Plan your crop rotation and field management with detailed seasonal calendars and reminders.</p>
            </div>
            <div class="tool-card fade-in delay-1" data-aos="fade-up" data-aos-delay="400">
                <div class="tool-icon">
                    <i class="fas fa-money-bill-wave"></i>
                </div>
                <h3>Income Tracking</h3>
                <p>Record all farm income sources including crop sales, livestock, and government schemes.</p>
            </div>
            <div class="tool-card fade-in delay-2" data-aos="fade-up" data-aos-delay="500">
                <div class="tool-icon">
                    <i class="fas fa-calendar-alt"></i>
                </div>
                <h3>Event Calendar</h3>
                <p>Get reminders for sowing, harvesting, pesticide spraying, and important farming dates.</p>
            </div>
        </div>
    </section>

    <!-- How It Works Section -->
    <section id="how-it-works" class="how-section">
        <div class="section-header" data-aos="fade-up">
            <h2>Get Started in <span>3 Simple Steps</span></h2>
            <p>Easy setup process designed for farmers of all technical backgrounds</p>
        </div>
        <div class="steps-grid">
            <div class="step-card fade-in delay-1" data-aos="fade-up">
                <div class="step-number">1</div>
                <h3>Download & Install</h3>
                <p>Download the APK file directly from our website or use any Android app installer. Takes just 2
                    minutes.</p>
            </div>
            <div class="step-card fade-in delay-2" data-aos="fade-up" data-aos-delay="100">
                <div class="step-number">2</div>
                <h3>Create Your Account</h3>
                <p>Sign up with your email or phone number. Set a secure password or use biometric authentication.</p>
            </div>
            <div class="step-card fade-in delay-3" data-aos="fade-up" data-aos-delay="200">
                <div class="step-number">3</div>
                <h3>Start Managing</h3>
                <p>Begin recording your farm expenses, labor, income, and all activities. Data saves automatically.</p>
            </div>
        </div>
    </section>

    <!-- Download Section -->
    <section id="download" class="download-section">
        <div class="download-card">
            <div class="download-content">
                <div class="download-icon">
                    <i class="fas fa-mobile-alt"></i>
                </div>
                <h2>Ready to Modernize Your Farm?</h2>
                <p>Join thousands of successful Indian farmers using Khedut Hisab. Take control of your farm finances
                    today with our premium, secure, and completely free application.</p>
                <div class="download-buttons">
                    <a href="#" class="btn btn-primary" download>
                        <i class="fas fa-download"></i>
                        Download APK
                    </a>
                </div>
                <div class="download-info">
                    <div class="download-info-item">
                        <div class="download-info-label">Current Version</div>
                        <div class="download-info-value">2.5.0</div>
                    </div>
                    <div class="download-info-item">
                        <div class="download-info-label">File Size</div>
                        <div class="download-info-value">18.5 MB</div>
                    </div>
                    <div class="download-info-item">
                        <div class="download-info-label">Requires</div>
                        <div class="download-info-value">Android 6.0+</div>
                    </div>
                    <div class="download-info-item">
                        <div class="download-info-label">Last Updated</div>
                        <div class="download-info-value">March 2026</div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Footer -->
    <footer>
        <div class="footer-content">
            <div class="footer-grid">
                <div class="footer-brand">
                    <a href="#" class="footer-logo">
                        <img src="icon.png" alt="Logo" style="height: 60px; width: 60px; border-radius: 15px; object-fit: cover; margin-right: 10px;">
                        Khedut Hisab
                    </a>
                    <p class="footer-desc">Committed to transforming Indian agriculture through digital innovation. A
                        secure, reliable, and user-friendly farm management solution designed by farmers, for farmers.
                    </p>
                </div>
                <div class="footer-links">
                    <h4>Product</h4>
                    <ul>
                        <li><a href="#features"><i class="fas fa-check-circle"></i> Features</a></li>
                        <li><a href="#tools"><i class="fas fa-check-circle"></i> Tools</a></li>
                        <li><a href="#how-it-works"><i class="fas fa-check-circle"></i> How it Works</a></li>
                        <li><a href="#download"><i class="fas fa-check-circle"></i> Download</a></li>
                    </ul>
                </div>
                <div class="footer-links">
                    <h4>Company</h4>
                    <ul>
                        <li><a href="#"><i class="fas fa-arrow-right"></i> About Us</a></li>
                        <li><a href="#"><i class="fas fa-arrow-right"></i> Blog</a></li>
                        <li><a href="#"><i class="fas fa-arrow-right"></i> Careers</a></li>
                        <li><a href="#"><i class="fas fa-arrow-right"></i> Contact</a></li>
                    </ul>
                </div>
                <div class="footer-links">
                    <h4>Legal</h4>
                    <ul>
                        <li><a href="#"><i class="fas fa-file-contract"></i> Privacy Policy</a></li>
                        <li><a href="#"><i class="fas fa-file-contract"></i> Terms of Service</a></li>
                        <li><a href="#"><i class="fas fa-file-contract"></i> Cookie Policy</a></li>
                        <li><a href="#"><i class="fas fa-file-contract"></i> Disclaimer</a></li>
                    </ul>
                </div>
            </div>
            <div class="footer-bottom">
                <div>&copy; 2026 Khedut Hisab. All rights reserved. | Built with <i class="fas fa-heart"
                        style="color: var(--accent);"></i> for Indian Farmers</div>
                <div class="footer-socials">
                    <a href="https://facebook.com" target="_blank" title="Facebook">
                        <i class="fab fa-facebook-f"></i>
                    </a>
                    <a href="https://twitter.com" target="_blank" title="Twitter">
                        <i class="fab fa-twitter"></i>
                    </a>
                    <a href="https://instagram.com" target="_blank" title="Instagram">
                        <i class="fab fa-instagram"></i>
                    </a>
                    <a href="https://youtube.com" target="_blank" title="YouTube">
                        <i class="fab fa-youtube"></i>
                    </a>
                </div>
            </div>
        </div>
    </footer>

    <!-- Scripts -->
    <script src="https://unpkg.com/aos@2.3.1/dist/aos.js"></script>
    <script>
        // Initialize AOS
        AOS.init({
            duration: 1200,
            once: true,
            offset: 100,
            easing: 'ease-out-cubic'
        });

        // Navbar scroll effect
        const navbar = document.getElementById('navbar');
        window.addEventListener('scroll', () => {
            if (window.scrollY > 100) {
                navbar.classList.add('scrolled');
            } else {
                navbar.classList.remove('scrolled');
            }
        });

        // Smooth scroll for navigation links
        document.querySelectorAll('a[href^="#"]').forEach(anchor => {
            anchor.addEventListener('click', function (e) {
                const href = this.getAttribute('href');
                if (href !== '#') {
                    e.preventDefault();
                    const target = document.querySelector(href);
                    if (target) {
                        target.scrollIntoView({ behavior: 'smooth', block: 'start' });
                    }
                }
            });
        });

        // Add fade-in animation on scroll
        const observerOptions = {
            threshold: 0.1,
            rootMargin: '0px 0px -50px 0px'
        };

        const observer = new IntersectionObserver((entries) => {
            entries.forEach(entry => {
                if (entry.isIntersecting) {
                    entry.target.classList.add('fade-in');
                }
            });
        }, observerOptions);

        document.querySelectorAll('.feature-card, .tool-card, .step-card').forEach(el => {
            observer.observe(el);
        });
    </script>
</body>

</html>