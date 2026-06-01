<%--
    autocuidado.jsp — Módulo de artículos de bienestar y autocuidado.
    GET /autocuidado             → todos los artículos
    GET /autocuidado?categoria=X → filtrar por categoría
    Proyecto Femy — GA7-220501096-AA2-EV02
    Autor: Jhon Eider Andrés García Botero
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="com.femy.modelo.CicloMenstrual" %>
<%
    request.setAttribute("moduloActivo", "autocuidado");
    request.setAttribute("tituloModulo", "Femy — Autocuidado");

    String faseActual = (String) request.getAttribute("faseActual");
    if (faseActual == null) faseActual = "Fértil";

    // Configurar el banner según la fase actual del ciclo
    String[] bannerConfig;
    switch (faseActual) {
        case "Período":       bannerConfig = new String[]{"🩸","Estás en tu período","Prioriza el descanso y la nutrición. Tu cuerpo lo necesita.","#9B1239","linear-gradient(135deg,#FFD6E0,#FFABC0)"}; break;
        case "Folicular":     bannerConfig = new String[]{"🌱","Fase folicular","Tu energía está en ascenso. Momento ideal para nuevos proyectos.","#1A6B40","linear-gradient(135deg,#D4F5E9,#A8E6CF)"}; break;
        case "Fértil":        bannerConfig = new String[]{"✨","Período fértil","Estás en tu máximo de vitalidad. ¡Aprovéchalo!","#7A5000","linear-gradient(135deg,#FFF8E7,#FFD97D)"}; break;
        case "Ovulación":     bannerConfig = new String[]{"🌟","Ovulación","Pico hormonal. Energía, confianza y claridad mental al máximo.","#7A5000","linear-gradient(135deg,#FFF8E7,#FFD97D)"}; break;
        case "Lútea":         bannerConfig = new String[]{"🌙","Fase lútea","Tiempo de introspección. Escucha tus necesidades.","#7B2D9E","linear-gradient(135deg,#EDD5F8,#C97FE8)"}; break;
        case "Premenstrual":  bannerConfig = new String[]{"💜","Fase premenstrual","La autocompasión es tu mejor herramienta ahora.","#7B2D9E","linear-gradient(135deg,#EDD5F8,#C97FE8)"}; break;
        default:              bannerConfig = new String[]{"🌸","Tu ciclo","Cuídate cada día.","#7B2D9E","linear-gradient(135deg,#EDD5F8,#C97FE8)"}; break;
    }
%>
<%@ include file="/vistas/fragmentos/encabezado.jsp" %>

<div class="modulo-encabezado">
    <h1 class="modulo-titulo">💜 Autocuidado</h1>
    <div class="fase-badge-enc"><%= faseActual %></div>
</div>

<!-- BANNER DE FASE ACTUAL -->
<div class="banner-fase" style="background:<%= bannerConfig[4] %>;">
    <div class="banner-fase-emoji" style="color:<%= bannerConfig[3] %>"><%= bannerConfig[0] %></div>
    <div>
        <h3 class="banner-fase-titulo" style="color:<%= bannerConfig[3] %>"><%= bannerConfig[1] %></h3>
        <p class="banner-fase-desc"   style="color:<%= bannerConfig[3] %>"><%= bannerConfig[2] %></p>
    </div>
</div>

<!-- FILTROS DE CATEGORÍA -->
<div class="categorias-scroll">
    <a href="${pageContext.request.contextPath}/autocuidado"
       class="chip-cat <%= request.getAttribute("categoriaFiltro") == null ? "activo" : "" %>">Todos</a>
    <a href="${pageContext.request.contextPath}/autocuidado?categoria=alivio"
       class="chip-cat <%= "alivio".equals(request.getAttribute("categoriaFiltro")) ? "activo" : "" %>">🩹 Alivio</a>
    <a href="${pageContext.request.contextPath}/autocuidado?categoria=nutricion"
       class="chip-cat <%= "nutricion".equals(request.getAttribute("categoriaFiltro")) ? "activo" : "" %>">🥗 Nutrición</a>
    <a href="${pageContext.request.contextPath}/autocuidado?categoria=ejercicio"
       class="chip-cat <%= "ejercicio".equals(request.getAttribute("categoriaFiltro")) ? "activo" : "" %>">🧘 Movimiento</a>
    <a href="${pageContext.request.contextPath}/autocuidado?categoria=remedios"
       class="chip-cat <%= "remedios".equals(request.getAttribute("categoriaFiltro")) ? "activo" : "" %>">🌿 Remedios</a>
    <a href="${pageContext.request.contextPath}/autocuidado?categoria=emocional"
       class="chip-cat <%= "emocional".equals(request.getAttribute("categoriaFiltro")) ? "activo" : "" %>">💆 Emocional</a>
</div>

<!-- ARTÍCULOS -->
<div class="articulos-grilla">

    <!-- Artículo 1 -->
    <div class="art-tarjeta" onclick="abrirArticulo('art1')">
        <div class="art-imagen" style="background:linear-gradient(135deg,#FFD6E0,#FF9CB0)">🩹</div>
        <div class="art-cuerpo">
            <span class="art-chip" style="background:#FFD6E0;color:#E8527A;">Alivio</span>
            <h3 class="art-titulo">Alivio del dolor del período</h3>
            <p class="art-preview">Técnicas probadas para reducir los cólicos menstruales y mejorar tu bienestar.</p>
            <div class="art-pie-tarjeta">
                <span class="art-tiempo">⏱ 5 min</span>
                <span class="art-leer">Leer más →</span>
            </div>
        </div>
    </div>

    <!-- Artículo 2 -->
    <div class="art-tarjeta" onclick="abrirArticulo('art2')">
        <div class="art-imagen" style="background:linear-gradient(135deg,#D4F5E9,#A8E6CF)">🌿</div>
        <div class="art-cuerpo">
            <span class="art-chip" style="background:#D4F5E9;color:#1A6B40;">Remedios</span>
            <h3 class="art-titulo">Remedios naturales para síntomas comunes</h3>
            <p class="art-preview">Infusiones y plantas medicinales respaldadas por la evidencia para el ciclo menstrual.</p>
            <div class="art-pie-tarjeta">
                <span class="art-tiempo">⏱ 7 min</span>
                <span class="art-leer">Leer más →</span>
            </div>
        </div>
    </div>

    <!-- Artículo 3 -->
    <div class="art-tarjeta" onclick="abrirArticulo('art3')">
        <div class="art-imagen" style="background:linear-gradient(135deg,#FFF8E7,#FFE8B0)">🥗</div>
        <div class="art-cuerpo">
            <span class="art-chip" style="background:#FFF8E7;color:#7A5A00;">Nutrición</span>
            <h3 class="art-titulo">Nutrición y autocuidado cíclico</h3>
            <p class="art-preview">Come de acuerdo a tu ciclo. Adapta tu alimentación a cada fase hormonal.</p>
            <div class="art-pie-tarjeta">
                <span class="art-tiempo">⏱ 10 min</span>
                <span class="art-leer">Leer más →</span>
            </div>
        </div>
    </div>

    <!-- Artículo 4 -->
    <div class="art-tarjeta" onclick="abrirArticulo('art4')">
        <div class="art-imagen" style="background:linear-gradient(135deg,#EDD5F8,#C97FE8)">🧘</div>
        <div class="art-cuerpo">
            <span class="art-chip" style="background:#EDD5F8;color:#7B2D9E;">Movimiento</span>
            <h3 class="art-titulo">Yoga para el ciclo menstrual</h3>
            <p class="art-preview">Posturas de yoga adaptadas a cada fase para aliviar tensiones y mejorar el bienestar.</p>
            <div class="art-pie-tarjeta">
                <span class="art-tiempo">⏱ 15 min</span>
                <span class="art-leer">Leer más →</span>
            </div>
        </div>
    </div>

    <!-- Artículo 5 -->
    <div class="art-tarjeta" onclick="abrirArticulo('art5')">
        <div class="art-imagen" style="background:linear-gradient(135deg,#E8F4FD,#BFE0F7)">💆</div>
        <div class="art-cuerpo">
            <span class="art-chip" style="background:#E8F4FD;color:#1A6B9E;">Emocional</span>
            <h3 class="art-titulo">Manejo emocional durante el ciclo</h3>
            <p class="art-preview">Técnicas para comprender y gestionar los cambios emocionales a lo largo del ciclo hormonal.</p>
            <div class="art-pie-tarjeta">
                <span class="art-tiempo">⏱ 8 min</span>
                <span class="art-leer">Leer más →</span>
            </div>
        </div>
    </div>

    <!-- Artículo 6 -->
    <div class="art-tarjeta" onclick="abrirArticulo('art6')">
        <div class="art-imagen" style="background:linear-gradient(135deg,#FFF0F3,#FFD6E0)">🏃</div>
        <div class="art-cuerpo">
            <span class="art-chip" style="background:#FFF0F3;color:#E8527A;">Movimiento</span>
            <h3 class="art-titulo">Ejercicio para cada fase del ciclo</h3>
            <p class="art-preview">Adapta tu rutina de ejercicio a las fases del ciclo para maximizar resultados.</p>
            <div class="art-pie-tarjeta">
                <span class="art-tiempo">⏱ 6 min</span>
                <span class="art-leer">Leer más →</span>
            </div>
        </div>
    </div>

</div><!-- fin articulos-grilla -->

<!-- MODAL ARTÍCULOS -->
<div id="modalArticulo" class="modal-art-overlay" style="display:none;">
    <div class="modal-art-contenido">
        <div class="modal-art-header">
            <button onclick="cerrarArticulo()" class="btn-atras">← Volver</button>
        </div>
        <div id="modalArtCuerpo" class="modal-art-cuerpo"></div>
    </div>
</div>

<script>
const articulosData = {
    art1: {
        titulo: "Alivio del dolor del período",
        emoji: "🩹",
        fondo: "linear-gradient(135deg,#FFD6E0,#FF9CB0)",
        cuerpo: `
            <h4>Calor terapéutico</h4>
            <p>Aplicar calor en el abdomen durante 15-20 minutos puede relajar la musculatura uterina y reducir los cólicos. Una bolsa de agua caliente o almohadilla eléctrica son muy efectivas.</p>
            <h4>Técnicas de respiración</h4>
            <p>La respiración abdominal profunda reduce la tensión muscular: inhala 4 segundos, mantén 2, exhala 6. Repite 10 veces cuando sientas dolor.</p>
            <h4>Masaje abdominal</h4>
            <p>Un masaje suave en círculos sobre el bajo vientre con aceite de lavanda o menta puede aliviar los cólicos y mejorar la circulación local.</p>
            <h4>Posiciones de alivio</h4>
            <p>La posición fetal (acostada de lado con las rodillas al pecho) puede reducir la presión abdominal significativamente.</p>
            <h4>Hidratación</h4>
            <p>Mantente bien hidratada con agua tibia o infusiones. Evita el café y el alcohol que pueden empeorar los cólicos.</p>`
    },
    art2: {
        titulo: "Remedios naturales para síntomas comunes",
        emoji: "🌿",
        fondo: "linear-gradient(135deg,#D4F5E9,#A8E6CF)",
        cuerpo: `
            <h4>Infusión de jengibre y canela</h4>
            <p>El jengibre tiene propiedades antiinflamatorias naturales. Prepara: 1 cm de jengibre rallado + 1 ramita de canela + agua caliente. Endulza con miel. Toma 2-3 tazas al día.</p>
            <h4>Té de manzanilla</h4>
            <p>La manzanilla tiene propiedades antiespasmódicas y relajantes que pueden reducir los cólicos y mejorar el sueño.</p>
            <h4>Magnesio y vitamina B6</h4>
            <p>El magnesio (frutos secos, legumbres, hojas verdes) y la vitamina B6 (plátanos, pollo) pueden reducir los síntomas del SPM.</p>
            <h4>Omega-3</h4>
            <p>Los ácidos grasos omega-3 (salmón, sardinas, chía, nueces) tienen propiedades antiinflamatorias que pueden reducir la intensidad de los cólicos.</p>`
    },
    art3: {
        titulo: "Nutrición y autocuidado cíclico",
        emoji: "🥗",
        fondo: "linear-gradient(135deg,#FFF8E7,#FFE8B0)",
        cuerpo: `
            <h4>Fase menstrual (días 1-5)</h4>
            <p>Alimentos ricos en hierro: espinacas, lentejas, carne magra. Vitamina C para absorber el hierro. Reduce sal y cafeína para evitar retención de líquidos.</p>
            <h4>Fase folicular (días 6-13)</h4>
            <p>Verduras crucíferas como brócoli y coliflor. Probióticos: yogur natural, kéfir. Proteína magra para apoyar la energía en aumento.</p>
            <h4>Fase ovulatoria (días 14-16)</h4>
            <p>Zinc: semillas de calabaza, garbanzos. Antioxidantes: frutas del bosque, tomates. Fibra: cereales integrales.</p>
            <h4>Fase lútea (días 17-28)</h4>
            <p>Magnesio: almendras, cacao puro, espinacas. Carbohidratos complejos para estabilizar el ánimo. Reduce cafeína y azúcar procesada.</p>`
    },
    art4: {
        titulo: "Yoga para el ciclo menstrual",
        emoji: "🧘",
        fondo: "linear-gradient(135deg,#EDD5F8,#C97FE8)",
        cuerpo: `
            <h4>Durante el período: yoga restaurativo</h4>
            <p>Evita las inversiones. Practica: Postura del niño (Balasana) 2-3 minutos, mariposa reclinada para abrir caderas, piernas contra la pared para reducir la fatiga.</p>
            <h4>Fase folicular: yoga dinámico</h4>
            <p>Con la energía en aumento puedes practicar yoga más activo: saludo al sol, posturas de equilibrio, flexiones hacia adelante.</p>
            <h4>Fase lútea: yoga suave</h4>
            <p>Torsiones suaves para detoxificar, respiración alternada para equilibrar el sistema nervioso, meditación para gestionar la sensibilidad emocional.</p>`
    },
    art5: {
        titulo: "Manejo emocional durante el ciclo",
        emoji: "💆",
        fondo: "linear-gradient(135deg,#E8F4FD,#BFE0F7)",
        cuerpo: `
            <h4>Comprendiendo la ciclicidad emocional</h4>
            <p>Las fluctuaciones hormonales afectan directamente los neurotransmisores como la serotonina. No estás siendo difícil, tu biología tiene su propio ritmo.</p>
            <h4>Técnicas de regulación emocional</h4>
            <p>Journaling: escribe 10 minutos al día sobre tus emociones. Técnica 5-4-3-2-1: nombra 5 cosas que ves, 4 que tocas, 3 que oyes, 2 que hueles, 1 que saboreas.</p>
            <h4>Autocompasión como práctica</h4>
            <p>Trata tus dificultades con la misma gentileza que tratarías a una amiga. Todas las personas menstruantes experimentan estos cambios.</p>
            <h4>Comunicar tus necesidades</h4>
            <p>Frases como "Hoy necesito más espacio" o "Podría necesitar apoyo extra esta semana" son formas de cuidado propio muy efectivas.</p>`
    },
    art6: {
        titulo: "Ejercicio para cada fase del ciclo",
        emoji: "🏃",
        fondo: "linear-gradient(135deg,#FFF0F3,#FFD6E0)",
        cuerpo: `
            <h4>Fase menstrual: descanso activo</h4>
            <p>Caminatas suaves, yoga restaurativo, natación suave. Escucha tu cuerpo; si hay dolor intenso, descansa sin culpa.</p>
            <h4>Fase folicular: construye fuerza</h4>
            <p>Tu mejor momento para entrenar. Los estrógenos mejoran la recuperación muscular. Practica: levantamiento de pesas, HIIT, actividades nuevas y retadoras.</p>
            <h4>Ovulación: máximo rendimiento</h4>
            <p>Pico de energía y fuerza. Ideal para: entrenamientos largos e intensos, deportes de equipo, actividades de alta coordinación.</p>
            <h4>Fase lútea: mantén la constancia</h4>
            <p>Reduce la intensidad gradualmente. El ejercicio moderado ayuda a reducir el SPM: pilates, natación, yoga y estiramientos.</p>`
    }
};

function abrirArticulo(id) {
    const art = articulosData[id];
    if (!art) return;
    document.getElementById('modalArtCuerpo').innerHTML = \`
        <div class="art-hero-full" style="background:\${art.fondo}">\${art.emoji}</div>
        <h1 class="art-titulo-full">\${art.titulo}</h1>
        <div class="art-cuerpo-full">\${art.cuerpo}</div>
    \`;
    document.getElementById('modalArticulo').style.display = 'flex';
    window.scrollTo(0, 0);
}

function cerrarArticulo() {
    document.getElementById('modalArticulo').style.display = 'none';
}
</script>

<%@ include file="/vistas/fragmentos/pie.jsp" %>
