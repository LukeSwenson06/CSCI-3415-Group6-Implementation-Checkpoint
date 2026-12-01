object Main {
    // Function evaluation and Boolean results.
    def validPass(pass: String): Boolean = pass == "day" || pass == "annual"

    // Short-circuit evaluation and expression-based control.
    def hikeDecision(rating: Int, pass: String): String =
        if (rating >= 7 && validPass(pass)) "Join hike" else "Skip hike"

    // Call-by-value: rating is evaluated before the method is called.
    // Call-by-name: pass is evaluated only when needed here.
    def canHike(rating: Int, pass: => String): Boolean =
        rating >= 7 && validPass(pass)

    // Exception handling: reject invalid ratings.
    def validateRating(rating: Int): String = {
        if (rating < 1 || rating > 10) throw new IllegalArgumentException("Invalid rating")
        "Valid rating"
    }

    def main(args: Array[String]): Unit = {
        println(hikeDecision(8, "day"))
        val trails = List(("Lake trail", 3), ("Forest trail", 7), ("Mountain trail", 9))
        // Lazy evaluation: compute the collection on its first use.
        // Higher-order functions: filter and map accept functions.
        lazy val eligible = trails.filter(t => t._2 <= 8).map(t => t._1).sorted
        println("Eligible trails:")
        eligible.foreach(println)
        // This exception is never thrown: the by-name argument is unused.
        assert(!canHike(5, throw new IllegalStateException("Pass evaluated")))
        // Try-catch-finally: recover from an invalid rating.
        try {
            println(validateRating(12))
        } catch {
            case e: IllegalArgumentException => println(e.getMessage)
        } finally {
            () // No resources to clean up in this example.
        }
    }
}
